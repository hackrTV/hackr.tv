require "rails_helper"

RSpec.describe "Admin site parts", type: :request do
  let!(:admin) { create(:grid_hackr, :admin, password: "hackthegrid") }
  let!(:operative) { create(:grid_hackr, password: "hackthegrid") }

  def log_in!(hackr)
    post "/grid/login", params: {hackr_alias: hackr.hackr_alias, password: "hackthegrid"}
  end

  it "denies non-admins" do
    log_in!(operative)

    get "/root/site_parts"
    expect(response).not_to have_http_status(:ok)

    post "/root/site_parts/wire/toggle", params: {enabled: true}
    expect(SitePart.count).to eq(0)
  end

  it "draws every part with its state" do
    log_in!(admin)
    get "/root/site_parts"

    body = response.body
    expect(response).to have_http_status(:ok)
    expect(body).to be_console_clean
    SitePart::PARTS.each do |key, part|
      expect(body).to include(ERB::Util.html_escape(part[:title]), %(action="/root/site_parts/#{key}/toggle"))
    end
    expect(body).to include("14 parts", "10 open", "4 admins only")
    expect(body.scan("ADMINS ONLY").size).to eq(4)
    expect(body.scan("[OPEN]").size).to eq(4)
    expect(body.scan("[CLOSE]").size).to eq(10)
    expect(body).to include('data-confirm="Close hackr.fm to everyone but admins?"')
    expect(body).not_to include("[HISTORY]", "[PARTS]")
    expect(body).to include("[FLAGS]")
  end

  it "flips a part, says so and records who did it" do
    log_in!(admin)

    post "/root/site_parts/wire/toggle", params: {enabled: true}
    expect(response).to redirect_to("/root/site_parts")
    expect(SitePart.enabled?(:wire)).to be(true)
    follow_redirect!
    expect(response.body).to include("[OK]", "The WIRE opened to everyone.")
    expect(response.body).to include('href="/root/site_parts/wire/history"')
    expect(response.body.scan("ADMINS ONLY").size).to eq(3)

    post "/root/site_parts/wire/toggle", params: {enabled: false}
    expect(SitePart.enabled?(:wire)).to be(false)
    follow_redirect!
    expect(response.body).to include("The WIRE closed to everyone but admins.")

    versions = SitePart.find_by!(slug: "wire").versions
    expect(versions.map(&:event)).to eq(%w[create update])
    expect(versions.map(&:whodunnit)).to eq([admin.id.to_s] * 2)
  end

  it "sets the state the button showed, so a stale or repeated click never inverts it" do
    log_in!(admin)
    get "/root/site_parts"
    expect(response.body).to include('name="enabled" value="true"')

    2.times { post "/root/site_parts/wire/toggle", params: {enabled: false} }
    expect(SitePart.enabled?(:wire)).to be(false)
    follow_redirect!
    expect(response.body).to include("The WIRE closed to everyone but admins.")

    post "/root/site_parts/wire/toggle"
    expect(response).to have_http_status(:bad_request)
  end

  it "flips tactical's own switch while the grid keeps it closed" do
    log_in!(admin)

    post "/root/site_parts/tactical/toggle", params: {enabled: true}
    expect(SitePart.own_states).to include(tactical: true)
    expect(SitePart.enabled?(:tactical)).to be(false)
    follow_redirect!
    expect(response.body).to include("TACTICAL GRID switched on, but stays admins-only until THE PULSE GRID opens.")
    expect(response.body).to include("ADMINS ONLY · VIA GRID")
    expect(response.body).to include('data-confirm="Close TACTICAL GRID to everyone but admins?"')
  end

  it "404s a part that does not exist, and the history of one that has no row" do
    log_in!(admin)

    post "/root/site_parts/nope/toggle", params: {enabled: true}
    expect(response).to have_http_status(:not_found)
    expect(SitePart.count).to eq(0)

    get "/root/site_parts/music/history"
    expect(response).to have_http_status(:not_found)
  end

  it "shows a part's history without an edit link" do
    log_in!(admin)
    post "/root/site_parts/music/toggle", params: {enabled: false}
    post "/root/site_parts/music/toggle", params: {enabled: true}

    get "/root/site_parts/music/history"

    body = response.body
    expect(response).to have_http_status(:ok)
    expect(body).to be_console_clean
    expect(body).to include("hackr.fm", "ROOT · SITE PART · HISTORY · music", "2 versions", admin.hackr_alias)
    expect(body).to include('<del class="rc-del">false</del>', '<ins class="rc-add">true</ins>')
    expect(body).to include('href="/root/site_parts"')
    expect(body).not_to include("[EDIT]", ">edit<")
  end
end

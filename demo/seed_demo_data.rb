# Fictional demo data for screenshots: 5 projects, 6 users, 150 work packages. Deletes all existing projects!
# Only for a throwaway OpenProject container, e.g.:
#   docker cp seed_demo_data.rb op-demo:/tmp/ && docker exec op-demo bash -c "cd /app && bundle exec rails runner /tmp/seed_demo_data.rb"
# Writes an API token for the admin user to /tmp/demo-token inside the container.
srand(42)
Project.where.not(identifier: nil).each { |p| p.destroy rescue nil }
admin = User.admin.first
names = [%w[Anna Berg], %w[Lukas Hoffmann], %w[Maria Santos], %w[Tom Becker], %w[Sofia Klein], %w[Jonas Wagner]]
users = names.map do |f, l|
  login = "#{f}.#{l}".downcase
  User.find_by(login: login) || User.create!(login: login, firstname: f, lastname: l, mail: "#{login}@example.com", status: :active, password: 'Demo-Passw0rd-123!', password_confirmation: 'Demo-Passw0rd-123!')
end
role = Role.find_by(name: 'Member') || ProjectRole.first
types = Type.where(name: ['Task', 'Bug', 'Feature', 'Milestone']).to_a
st = Status.all.index_by(&:name); pr = IssuePriority.all.index_by(&:name)
puts "statuses: #{st.keys.inspect} prios: #{pr.keys.inspect} types: #{types.map(&:name)}"
subjects = {
  'Website Relaunch' => ['Design new landing page', 'Migrate blog articles', 'Set up CDN', 'Accessibility audit', 'Cookie banner update', 'SEO redirects', 'Contact form validation', 'Image optimisation', 'Footer navigation', 'Performance budget'],
  'Mobile App' => ['Push notifications', 'Offline mode', 'Login with SSO', 'Crash on Android 14', 'Dark mode', 'App store screenshots', 'In-app feedback', 'Onboarding flow', 'Deep links', 'Battery usage'],
  'Customer Portal' => ['Invoice download', 'Password reset mail', 'Ticket overview', 'Two-factor authentication', 'Contract upload', 'Address change form', 'Search in documents', 'Session timeout', 'Export as CSV', 'Usage dashboard'],
  'IT Infrastructure' => ['Renew TLS certificates', 'Backup restore test', 'Upgrade database server', 'Firewall rule review', 'Monitoring alerts', 'Patch file server', 'VPN capacity', 'Decommission old VMs', 'Log retention', 'Disaster recovery plan'],
  'Marketing Q1' => ['Newsletter January', 'Trade fair booth', 'Case study', 'Webinar series', 'Social media plan', 'Product brochure', 'Press release', 'Partner campaign', 'Landing page copy', 'Customer survey'],
}
now = Time.current
subjects.each do |pname, subs|
  p = Project.create!(name: pname, identifier: pname.parameterize, public: false, active: true, workspace_type: 'project')
  Type.all.each { |t| t.projects << p }; p.enabled_module_names = %w[work_package_tracking]; p.save!
  users.each { |u| Member.create!(project: p, principal: u, roles: [role]) }
  Member.create!(project: p, principal: admin, roles: [role]) rescue nil
  (subs * 3).each_with_index do |s, i|
    subj = i < subs.size ? s : "#{s} – part #{i / subs.size + 1}"
    created = now - rand(1..120).days
    r = rand
    status = r < 0.55 ? st['New'] : r < 0.75 ? st['In progress'] : r < 0.82 ? st['On hold'] : r < 0.95 ? st['Closed'] : st['Rejected']
    prio = [pr['Normal']] * 6 + [pr['Low']] * 2 + [pr['High']] * 2 + [pr['Immediate']]
    due = rand < 0.3 ? nil : (now.to_date + rand(-40..60))
    # mostly 3–20 days; some long runs, some missing start dates, a few start dates without due date
    start = if due.nil? then (rand < 0.2 ? now.to_date + rand(-30..10) : nil)
            elsif rand < 0.12 then nil
            else due - (rand < 0.08 ? rand(95..150) : rand(3..20))
            end
    type = types.sample
    start = due if type.name == 'Milestone'  # milestones have a single date in OpenProject
    wp = WorkPackage.new(project: p, type: type, subject: subj, status: status, priority: prio.sample, author: users.sample,
                         assigned_to: rand < 0.25 ? nil : users.sample, responsible: rand < 0.4 ? nil : users.sample,
                         start_date: start, due_date: due)
    wp.save!(validate: false)
    wp.update_columns(created_at: created, updated_at: [created + rand(0..90).days, now].min)
  end
end
tok = Token::API.create!(user: admin)
File.write('/tmp/demo-token', tok.plain_value)
puts "WPs: #{WorkPackage.count}"

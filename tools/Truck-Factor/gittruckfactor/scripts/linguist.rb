require 'rugged'
require 'linguist'

repo = Rugged::Repository.new(ARGV[0])
project = Linguist::Repository.new(repo, repo.head.target_id)
project.breakdown_by_file.each do |language, files|
  files.each { |file| puts "#{language};#{file}" }
end

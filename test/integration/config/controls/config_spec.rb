# frozen_string_literal: true

describe file('/tmp/master') do
  its('content') { should eq "/- /tmp/auto.top --timeout 120\n# /- /tmp/auto.old\n/- /tmp/auto.other\n" }
end

describe file('/tmp/auto.top') do
  its('content') { should eq "/a.b -fstype=nfs4,ro,sync files:/top\n/axb keep\n" }
end

describe file('/tmp/auto.other') do
  its('content') { should eq "/other -fstype=nfs4 [2001:db8::7]:/other\n" }
end

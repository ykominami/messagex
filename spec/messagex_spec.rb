RSpec.describe Messagex do
  subject(:messages) { described_class::Messagex.new("OK", 10, :warn, logger) }

  let(:logger) { instance_spy(Messagex::Loggerx) }

  it "has a version number" do
    expect(Messagex::VERSION).not_to be_nil
  end

  describe "#ec" do
    it "keeps the initial exit status" do
      expect(messages.ec("OK")).to eq(10)
    end

    it "registers the built-in errors after the initial status" do
      expect(messages.ec("EXIT_CODE_CANNOT_READ_FILE")).to eq(11)
    end

    it "returns nil for an unknown status" do
      expect(messages.ec("UNKNOWN")).to be_nil
    end
  end

  describe "#add_exitcode" do
    it "keeps the original code when a name is registered twice" do
      messages.add_exitcode("CUSTOM")
      original = messages.ec("CUSTOM")
      messages.add_exitcode("CUSTOM")
      expect(messages.ec("CUSTOM")).to eq(original)
    end

    it "does not skip a number after a duplicate" do
      messages.add_exitcode("FIRST")
      messages.add_exitcode("FIRST")
      messages.add_exitcode("SECOND")
      expect(messages.ec("SECOND")).to eq(messages.ec("FIRST") + 1)
    end
  end

  describe "logging" do
    %i[debug info warn error fatal].each do |level|
      it "forwards #{level} messages to the supplied logger" do
        messages.public_send("output_#{level}", "example")
        expect(logger).to have_received(level).with("example")
      end
    end
  end

  describe "file operations" do
    before { messages.register_exc }

    it "returns the result of a successful read" do
      expect(messages.exc_file_read("input") { "contents" }).to eq("contents")
    end

    it "exits with the read status after an IO error", :aggregate_failures do
      expect { messages.exc_file_read("input") { raise IOError } }
        .to raise_error(SystemExit) { |error| expect(error.status).to eq(messages.ec("EXIT_CODE_CANNOT_READ_FILE")) }
    end

    it "logs the failed operation and exits with the write status", :aggregate_failures do
      expect { messages.exc_file_write("output") { raise Errno::EACCES } }
        .to raise_error(SystemExit) { |error| expect(error.status).to eq(messages.ec("EXIT_CODE_CANNOT_WRITE_FILE")) }
      expect(logger).to have_received(:fatal).with("Cannot write file output")
    end

    it "lets unrelated exceptions propagate" do
      expect { messages.exc_file_open("input") { raise ArgumentError } }.to raise_error(ArgumentError)
    end
  end
end

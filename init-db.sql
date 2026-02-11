-- ========================================
-- Asterisk PostgreSQL Database Schema
-- ========================================

-- Set timezone
SET timezone = 'Asia/Ho_Chi_Minh';

-- ========================================
-- CDR (Call Detail Records) Table
-- ========================================
CREATE TABLE IF NOT EXISTS cdr (
    id SERIAL PRIMARY KEY,
    calldate TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    clid VARCHAR(80),
    src VARCHAR(80),
    dst VARCHAR(80),
    dcontext VARCHAR(80),
    channel VARCHAR(80),
    dstchannel VARCHAR(80),
    lastapp VARCHAR(80),
    lastdata VARCHAR(80),
    duration INTEGER DEFAULT 0,
    billsec INTEGER DEFAULT 0,
    disposition VARCHAR(45),
    amaflags INTEGER DEFAULT 0,
    accountcode VARCHAR(20),
    uniqueid VARCHAR(150) NOT NULL,
    userfield VARCHAR(255),
    peeraccount VARCHAR(80),
    linkedid VARCHAR(150),
    sequence INTEGER DEFAULT 0
);

-- Indexes for CDR
CREATE INDEX idx_cdr_calldate ON cdr(calldate);
CREATE INDEX idx_cdr_dst ON cdr(dst);
CREATE INDEX idx_cdr_src ON cdr(src);
CREATE INDEX idx_cdr_uniqueid ON cdr(uniqueid);
CREATE INDEX idx_cdr_disposition ON cdr(disposition);

-- ========================================
-- CEL (Channel Event Logging) Table
-- ========================================
CREATE TABLE IF NOT EXISTS cel (
    id SERIAL PRIMARY KEY,
    eventtype VARCHAR(30) NOT NULL,
    eventtime TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    userdeftype VARCHAR(255),
    cid_name VARCHAR(80),
    cid_num VARCHAR(80),
    cid_ani VARCHAR(80),
    cid_rdnis VARCHAR(80),
    cid_dnid VARCHAR(80),
    exten VARCHAR(80),
    context VARCHAR(80),
    channame VARCHAR(80),
    appname VARCHAR(80),
    appdata VARCHAR(512),
    amaflags INTEGER,
    accountcode VARCHAR(20),
    peeraccount VARCHAR(20),
    uniqueid VARCHAR(150) NOT NULL,
    linkedid VARCHAR(150),
    peer VARCHAR(80),
    userfield VARCHAR(255),
    extra VARCHAR(512)
);

-- Indexes for CEL
CREATE INDEX idx_cel_uniqueid ON cel(uniqueid);
CREATE INDEX idx_cel_linkedid ON cel(linkedid);
CREATE INDEX idx_cel_eventtime ON cel(eventtime);
CREATE INDEX idx_cel_eventtype ON cel(eventtype);

-- ========================================
-- Extensions Table (for dynamic extensions)
-- ========================================
CREATE TABLE IF NOT EXISTS extensions (
    id SERIAL PRIMARY KEY,
    extension VARCHAR(20) NOT NULL UNIQUE,
    password VARCHAR(128) NOT NULL,
    name VARCHAR(100),
    email VARCHAR(100),
    context VARCHAR(80) DEFAULT 'internal',
    callerid VARCHAR(100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    active BOOLEAN DEFAULT TRUE
);

-- Sample extensions
INSERT INTO extensions (extension, password, name, email, callerid) VALUES
    ('101', 'secret123', 'John Doe', 'john@example.com', 'John Doe <101>'),
    ('102', 'secret123', 'Jane Smith', 'jane@example.com', 'Jane Smith <102>'),
    ('103', 'secret123', 'Bob Support', 'bob@example.com', 'Bob Support <103>')
ON CONFLICT (extension) DO NOTHING;

-- ========================================
-- Queue Members Table
-- ========================================
CREATE TABLE IF NOT EXISTS queue_members (
    id SERIAL PRIMARY KEY,
    queue_name VARCHAR(128) NOT NULL,
    interface VARCHAR(128) NOT NULL,
    membername VARCHAR(128),
    state_interface VARCHAR(128),
    penalty INTEGER DEFAULT 0,
    paused BOOLEAN DEFAULT FALSE,
    wrapuptime INTEGER DEFAULT 0,
    UNIQUE(queue_name, interface)
);

-- Sample queue members
INSERT INTO queue_members (queue_name, interface, membername, penalty) VALUES
    ('sales-queue', 'PJSIP/101', 'John Doe', 0),
    ('sales-queue', 'PJSIP/102', 'Jane Smith', 0),
    ('support-queue', 'PJSIP/103', 'Bob Support', 0)
ON CONFLICT (queue_name, interface) DO NOTHING;

-- ========================================
-- Queue Log Table
-- ========================================
CREATE TABLE IF NOT EXISTS queue_log (
    id SERIAL PRIMARY KEY,
    time TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    callid VARCHAR(80) NOT NULL,
    queuename VARCHAR(128),
    agent VARCHAR(128),
    event VARCHAR(32),
    data1 VARCHAR(100),
    data2 VARCHAR(100),
    data3 VARCHAR(100),
    data4 VARCHAR(100),
    data5 VARCHAR(100)
);

CREATE INDEX idx_queue_log_time ON queue_log(time);
CREATE INDEX idx_queue_log_callid ON queue_log(callid);
CREATE INDEX idx_queue_log_queuename ON queue_log(queuename);

-- ========================================
-- Voicemail Messages Table
-- ========================================
CREATE TABLE IF NOT EXISTS voicemail_messages (
    id SERIAL PRIMARY KEY,
    msgnum INTEGER NOT NULL,
    dir VARCHAR(255) NOT NULL,
    context VARCHAR(80) DEFAULT 'default',
    macrocontext VARCHAR(80),
    callerid VARCHAR(80),
    origtime INTEGER,
    duration INTEGER,
    mailboxuser VARCHAR(80),
    mailboxcontext VARCHAR(80),
    recording BYTEA,
    flag VARCHAR(30),
    category VARCHAR(30),
    msg_id VARCHAR(40)
);

CREATE INDEX idx_vm_dir ON voicemail_messages(dir);
CREATE INDEX idx_vm_mailboxuser ON voicemail_messages(mailboxuser);

-- ========================================
-- SIP Peers Table (for Realtime)
-- ========================================
CREATE TABLE IF NOT EXISTS ps_endpoints (
    id VARCHAR(40) PRIMARY KEY,
    transport VARCHAR(40),
    aors VARCHAR(200),
    auth VARCHAR(40),
    context VARCHAR(40),
    disallow VARCHAR(200),
    allow VARCHAR(200),
    direct_media BOOLEAN DEFAULT FALSE,
    connected_line_method VARCHAR(40),
    direct_media_method VARCHAR(40),
    direct_media_glare_mitigation VARCHAR(40),
    disable_direct_media_on_nat BOOLEAN DEFAULT FALSE,
    dtmf_mode VARCHAR(40) DEFAULT 'rfc4733',
    external_media_address VARCHAR(40),
    force_rport BOOLEAN DEFAULT TRUE,
    ice_support BOOLEAN DEFAULT FALSE,
    identify_by VARCHAR(40),
    mailboxes VARCHAR(40),
    moh_suggest VARCHAR(40),
    outbound_auth VARCHAR(40),
    outbound_proxy VARCHAR(40),
    rewrite_contact BOOLEAN DEFAULT FALSE,
    rtp_ipv6 BOOLEAN DEFAULT FALSE,
    rtp_symmetric BOOLEAN DEFAULT TRUE,
    send_diversion BOOLEAN DEFAULT TRUE,
    send_pai BOOLEAN DEFAULT FALSE,
    send_rpid BOOLEAN DEFAULT FALSE,
    timers_min_se INTEGER DEFAULT 90,
    timers VARCHAR(40) DEFAULT 'yes',
    timers_sess_expires INTEGER DEFAULT 1800,
    callerid VARCHAR(40),
    callerid_privacy VARCHAR(40),
    callerid_tag VARCHAR(40),
    trust_id_inbound BOOLEAN DEFAULT FALSE,
    trust_id_outbound BOOLEAN DEFAULT FALSE,
    use_ptime BOOLEAN DEFAULT FALSE,
    use_avpf BOOLEAN DEFAULT FALSE,
    media_encryption VARCHAR(40) DEFAULT 'no',
    inband_progress BOOLEAN DEFAULT FALSE,
    call_group VARCHAR(40),
    pickup_group VARCHAR(40),
    named_call_group VARCHAR(40),
    named_pickup_group VARCHAR(40),
    device_state_busy_at INTEGER DEFAULT 0,
    t38_udptl BOOLEAN DEFAULT FALSE,
    t38_udptl_ec VARCHAR(40) DEFAULT 'none',
    t38_udptl_maxdatagram INTEGER DEFAULT 0,
    fax_detect BOOLEAN DEFAULT FALSE,
    t38_udptl_nat BOOLEAN DEFAULT FALSE,
    t38_udptl_ipv6 BOOLEAN DEFAULT FALSE,
    tone_zone VARCHAR(40),
    language VARCHAR(40),
    one_touch_recording BOOLEAN DEFAULT FALSE,
    record_on_feature VARCHAR(40),
    record_off_feature VARCHAR(40),
    rtp_engine VARCHAR(40) DEFAULT 'asterisk',
    allow_transfer BOOLEAN DEFAULT TRUE,
    allow_subscribe BOOLEAN DEFAULT TRUE,
    sdp_owner VARCHAR(40),
    sdp_session VARCHAR(40),
    tos_audio VARCHAR(10),
    tos_video VARCHAR(10),
    cos_audio INTEGER,
    cos_video INTEGER,
    sub_min_expiry INTEGER DEFAULT 60,
    from_domain VARCHAR(40),
    from_user VARCHAR(40),
    mwi_from_user VARCHAR(40),
    dtls_verify VARCHAR(40),
    dtls_rekey VARCHAR(40),
    dtls_cert_file VARCHAR(200),
    dtls_private_key VARCHAR(200),
    dtls_cipher VARCHAR(200),
    dtls_ca_file VARCHAR(200),
    dtls_ca_path VARCHAR(200),
    dtls_setup VARCHAR(40),
    srtp_tag_32 BOOLEAN DEFAULT FALSE,
    media_address VARCHAR(40),
    redirect_method VARCHAR(40),
    set_var TEXT,
    message_context VARCHAR(40),
    accountcode VARCHAR(40)
);

-- ========================================
-- Views for Reports
-- ========================================

-- Daily call statistics
CREATE OR REPLACE VIEW daily_call_stats AS
SELECT 
    DATE(calldate) as call_date,
    COUNT(*) as total_calls,
    SUM(CASE WHEN disposition = 'ANSWERED' THEN 1 ELSE 0 END) as answered_calls,
    SUM(CASE WHEN disposition = 'NO ANSWER' THEN 1 ELSE 0 END) as missed_calls,
    SUM(CASE WHEN disposition = 'BUSY' THEN 1 ELSE 0 END) as busy_calls,
    SUM(CASE WHEN disposition = 'FAILED' THEN 1 ELSE 0 END) as failed_calls,
    ROUND(AVG(duration), 2) as avg_duration,
    SUM(billsec) as total_talk_time,
    ROUND(AVG(billsec), 2) as avg_talk_time
FROM cdr
GROUP BY DATE(calldate)
ORDER BY call_date DESC;

-- Extension statistics
CREATE OR REPLACE VIEW extension_stats AS
SELECT 
    src as extension,
    COUNT(*) as outbound_calls,
    SUM(CASE WHEN disposition = 'ANSWERED' THEN 1 ELSE 0 END) as successful_calls,
    SUM(billsec) as total_talk_time,
    ROUND(AVG(billsec), 2) as avg_talk_time
FROM cdr
WHERE src ~ '^\d{3}$'  -- Only internal extensions (3 digits)
GROUP BY src
ORDER BY outbound_calls DESC;

-- Hourly call distribution
CREATE OR REPLACE VIEW hourly_call_distribution AS
SELECT 
    EXTRACT(HOUR FROM calldate) as hour,
    COUNT(*) as call_count,
    SUM(CASE WHEN disposition = 'ANSWERED' THEN 1 ELSE 0 END) as answered
FROM cdr
WHERE calldate >= CURRENT_DATE - INTERVAL '7 days'
GROUP BY EXTRACT(HOUR FROM calldate)
ORDER BY hour;

-- ========================================
-- Functions
-- ========================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger for extensions table
CREATE TRIGGER update_extensions_updated_at 
    BEFORE UPDATE ON extensions
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ========================================
-- Grant Permissions
-- ========================================
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO asterisk;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO asterisk;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public TO asterisk;

-- ========================================
-- Comments
-- ========================================
COMMENT ON TABLE cdr IS 'Call Detail Records - stores all call information';
COMMENT ON TABLE cel IS 'Channel Event Logging - detailed call events';
COMMENT ON TABLE extensions IS 'SIP extension configurations';
COMMENT ON TABLE queue_members IS 'Queue member configurations';
COMMENT ON TABLE queue_log IS 'Queue event logging';
COMMENT ON VIEW daily_call_stats IS 'Daily aggregated call statistics';
COMMENT ON VIEW extension_stats IS 'Per-extension call statistics';
COMMENT ON VIEW hourly_call_distribution IS 'Hourly call distribution for last 7 days';
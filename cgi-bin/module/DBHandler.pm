package DBHandler;

use strict;
use warnings;
use DBI;
use lib '/usr/local/apache2/cgi-bin/module';
use BaseApp;
use LogHandler;
use Constants;

#####################################################
# DB接続
# @return 成功：true,接続ハンドル 失敗：false
#####################################################
sub db_connect{
    LogHandler::output_info_log(Constants::LOG_MESSAGE_START_DB_CONNECT);
    #----------------------
    # 接続情報
    #----------------------
    my $dbname = BaseApp::DB_NAME;
    my $host = BaseApp::HOST;
    my $port = BaseApp::PORT;
    my $driver = BaseApp::DRIVER;
    my $dsn = "DBI:$driver:dbname=$dbname;host=$host;port=$port";
    my $user = BaseApp::USER;
    my $password = BaseApp::PASSWORD;
    my $dbh;
    #----------------------
    # 接続処理
    #----------------------
    eval{
        $dbh = DBI->connect($dsn, $user, $password, {
            RaiseError => 1,
            AutoCommit => 1,
            pg_enable_utf8 => 1
        });
        if ($@) {
            LogHandler::output_error_log(Constants::LOG_MESSAGE_ERR_DB_CONNECT);
            LogHandler::output_info_log(Constants::LOG_MESSAGE_END_DB_CONNECT);
            return {
                result => Constants::FALSE
            }
        }
    };
    LogHandler::output_info_log(Constants::LOG_MESSAGE_END_DB_CONNECT);
    return {
        result => Constants::TRUE,
        db_handler => $dbh  
    };
}
#####################################################
# DB接続解除
# @param DBハンドラー
# @return 成功：true,接続ハンドル 失敗：false
#####################################################
sub db_disconnect{
    eval{
        my ($dbh) = @_;
        $dbh->disconnect();
    };
    if($@){
        LogHandler::output_error_log(Constants::LOG_MESSAGE_ERR_DB_DISCONNECT);
    }
};
1; #perlモジュールは真値で終わる必要があるため
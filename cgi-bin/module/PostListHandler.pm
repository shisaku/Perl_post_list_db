package PostListHandler;

use strict;
use warnings;
# モジュール系
use lib '/usr/local/apache2/cgi-bin/module';
use BaseApp;
use Constants;
use LogHandler;
use Data::Dumper;
use DBHandler;
#####################################################
# 投稿ファイルの中身をヘッダ付きで返却
# @return:投稿ファイルの中身(配列)
#####################################################
sub get_all_post_list{
    LogHandler::output_info_log(Constants::LOG_MESSAGE_START_GET_ALL_POST_LIST);
    my @post_list_array;
    my $is_check;
    my @select_result;
    my $db_handler;
    eval{
        #----------------------
        # DB接続
        #---------------------
        my $db_connect_result = DBHandler::db_connect();
        my $is_result_db_connect = $db_connect_result->{result};
        unless($is_result_db_connect){
            die();
        };
        #----------------------
        # SQLの実行
        #---------------------
        $db_handler = $db_connect_result->{db_handler};
        my $sql_get_all_post = "SELECT id , content , createdate FROM t_postlist WHERE delete_flg = '0' ORDER BY id";
        my $sth = $db_handler->prepare($sql_get_all_post);
        $sth->execute();
        @select_result = @{ $sth->fetchall_arrayref() };
    };
    #----------------------
    # 例外処理
    #----------------------
    if($@){
        chomp $@;
        my $error_message = $@;
        LogHandler::output_info_log(Constants::LOG_MESSAGE_END_GET_ALL_POST_LIST);
        DBHandler::db_disconnect($db_handler);
        return{
            result => Constants::FALSE,
            error_message => $error_message
        };
    };
    #----------------------
    # 終了処理
    #----------------------
    LogHandler::output_info_log(Constants::LOG_MESSAGE_END_GET_ALL_POST_LIST);
    DBHandler::db_disconnect($db_handler);
    return{
        result => Constants::TRUE,
        data => \@select_result
    };
}
#####################################################
# 新規投稿を登録
# @param 投稿ID
# @param 投稿内容
# @return 成功（true）
# @return 失敗（false）
#####################################################
sub register_new_post{
    LogHandler::output_info_log(Constants::LOG_MESSAGE_START_REGISTER_POST_LIST);
    (my $post_content) = @_;
    # 現在日時を取得
    my $current_datetime = BaseApp::get_current_datetime();
    my $db_handler;
    eval{
        #----------------------
        # DB接続
        #---------------------
        my $db_connect_result = DBHandler::db_connect();
        my $is_result_db_connect = $db_connect_result->{result};
        unless($is_result_db_connect){
            die();
        };
        #----------------------
        # SQLの実行
        #---------------------
        $db_handler = $db_connect_result->{db_handler};
        my $sql_register_post_list = "INSERT INTO t_postlist(content,createdate,updatedate,delete_flg) VALUES (?,?,?,?)";
        my $sth = $db_handler->prepare($sql_register_post_list);
        $sth->execute("$post_content" , "$current_datetime" , "$current_datetime" , "0");
    };
    #----------------------
    # 例外処理
    #----------------------
    if($@){
        chomp $@;
        LogHandler::output_error_log(Constants::LOG_MESSAGE_ERR_NOT_FOUND_POST_LIST_FILE);
        LogHandler::output_info_log(Constants::LOG_MESSAGE_END_REGISTER_POST_LIST);
        DBHandler::db_disconnect($db_handler);
        return{
            result => Constants::FALSE,
            error_message => $@
        };
    };
    #----------------------
    # 終了処理
    #----------------------
    LogHandler::output_info_log(Constants::LOG_MESSAGE_END_REGISTER_POST_LIST);
    DBHandler::db_disconnect($db_handler);
    return{
        result => Constants::TRUE,
    };
}
#####################################################
# 投稿削除処理（論理削除）
# @param post_id =  投稿ID
# @return result = 重複なし（true）
# @return result = 重複あり（false）
#####################################################
sub delete_post_list{
    LogHandler::output_info_log(Constants::LOG_MESSAGE_START_DELETE_POST_LIST);
    (my $delete_post_id) = @_;
    my $db_handler;
    # 現在日時を取得
    my $current_datetime = BaseApp::get_current_datetime();
    eval{
        #----------------------
        # DB接続
        #---------------------
        my $db_connect_result = DBHandler::db_connect();
        my $is_result_db_connect = $db_connect_result->{result};
        unless($is_result_db_connect){
            die();
        };
        #----------------------
        # SQLの実行
        #---------------------
        $db_handler = $db_connect_result->{db_handler};
        my $sql_register_post_list = "UPDATE t_postlist SET updatedate = ?, delete_flg = ? WHERE id = ?";
        my $sth = $db_handler->prepare($sql_register_post_list);
        $sth->execute("$current_datetime" , "1" , "$delete_post_id");
    };
    #----------------------
    # 例外処理
    #----------------------
    if($@){
        chomp $@;
        my $error_message = $@;
        LogHandler::output_error_log($error_message);
        LogHandler::output_info_log(Constants::LOG_MESSAGE_END_DELETE_POST_LIST);
        DBHandler::db_disconnect($db_handler);
        return{
            result => Constants::FALSE,
            error_message => $@
        };
    };
    #----------------------
    # 終了処理
    #----------------------
    LogHandler::output_info_log(Constants::LOG_MESSAGE_END_DELETE_POST_LIST);
    DBHandler::db_disconnect($db_handler);
    return{
        result => Constants::TRUE,
    };
}
1; #perlモジュールは真値で終わる必要があるため

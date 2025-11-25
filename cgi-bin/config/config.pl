{
    FILE_PATH => {
        post_list_csv => '/usr/local/apache2/data/input_files/post_list.csv',
        post_list_id_count_file_path => '/usr/local/apache2/cgi-bin/config/post_list_id_count.pl',
        log_folder_path => '/var/log/action_log/'
    },
    DB =>{
        dbname => 'post-list',
        host => 'postgres',
        port => '5432',
        driver => 'Pg',
        user => 'postgres',
        password => 'password'
    }
}

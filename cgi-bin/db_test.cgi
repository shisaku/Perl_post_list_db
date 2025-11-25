#!/usr/bin/perl
use DBI;
use CGI;

my $cgi = CGI->new;
print $cgi->header('text/html; charset=UTF-8');
#####################################################
# DB接続
#####################################################
my $dbname = "post-list";
my $host = "postgres";
my $port = "5432";
my $dsn = "DBI:Pg:dbname=$dbname;host=$host;port=$port";
my $user = "postgres";
my $password = "password";

my $dbh = DBI->connect($dsn, $user, $password, {
    RaiseError => 1,
    AutoCommit => 1,
    pg_enable_utf8 => 1
});

#####################################################
# ユーザー一覧表示
#####################################################
my $sth = $dbh->prepare("SELECT id, name, age, created_at FROM users ORDER BY id");
$sth->execute();

print <<EOF;
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>ユーザー一覧</title>
</head>
<body>
    <h1>ユーザー一覧</h1>
    <table border="1">
        <tr>
            <th>ID</th>
            <th>名前</th>
            <th>年齢</th>
            <th>登録日時</th>
        </tr>
EOF

while (my ($id, $name, $age, $created_at) = $sth->fetchrow_array()) {
    print "<tr>";
    print "<td>$id</td>";
    print "<td>$name</td>";
    print "<td>$age</td>";
    print "<td>$created_at</td>";
    print "</tr>\n";
}

print <<EOF;
    </table>
</body>
</html>
EOF

$dbh->disconnect();

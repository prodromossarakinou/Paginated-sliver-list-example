import 'package:test124/core/pagination/paged_scroll_logic.dart';
import 'package:test124/features/users/data/users_api.dart';
import 'package:test124/features/users/models/user_record.dart';
import 'package:test124/features/users/users_config.dart';

class UsersPaginationLogic extends PagedScrollLogic<UserRecord> {
  UsersPaginationLogic({required UsersApi api})
      : super(
          api: api,
          initialPage: kInitialPage,
        );
}

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:ulektz/ui/AddTo_Cart/View/AddToCart_ButtonView.dart';
import 'package:ulektz/ui/Addresse_page/view/adress_type.dart';
import 'package:ulektz/ui/Addresse_page/view/billing_address.dart';
import 'package:ulektz/ui/Addresse_page/view/shipping_address.dart';
import 'package:ulektz/ui/Category/Category_view/Category_view.dart';
import 'package:ulektz/ui/Category/Category_view/SubCatecoryView.dart';
// import 'package:ulektz/ui/Category/Category_view/SubcatchildlistView.dart';
import 'package:ulektz/ui/Category/Category_view/BothCategoryView.dart';
import 'package:ulektz/ui/account_settings/view/account_settings_view.dart';
import 'package:ulektz/ui/checkout/view/my_checkout_view.dart';
import 'package:ulektz/ui/help/view/help_view.dart';
import 'package:ulektz/ui/home_books/view/search_books_page.dart';
import 'package:ulektz/ui/home_books/view/seeMore_Book_view.dart';
import 'package:ulektz/ui/home_search/view/ebook_filter_view.dart';
import 'package:ulektz/ui/home_search/view/home_search_view.dart';
import 'package:ulektz/ui/home_search/view/pick_ebook_categoty_key_view.dart';
import 'package:ulektz/ui/home_search/view/pick_ebook_key_view.dart';
import 'package:ulektz/ui/login_and_register/view/forgot_password_view.dart';
import 'package:ulektz/ui/login_and_register/view/email_verify.dart';
import 'package:ulektz/ui/login_and_register/view/login_view.dart';
import 'package:ulektz/ui/login_and_register/view/otp_verify_view.dart';
import 'package:ulektz/ui/login_and_register/view/register_complete_view.dart';
import 'package:ulektz/ui/login_and_register/view/register_view.dart';
import 'package:ulektz/ui/login_and_register/view/set_password_view.dart';
import 'package:ulektz/ui/my_book/epub/view/epub_view.dart';
import 'package:ulektz/ui/my_book/epub/view/free_flow_epub_view.dart';
import 'package:ulektz/ui/my_book/pdf/view/load_encrypted_pdf_view.dart';
import 'package:ulektz/ui/my_book/pdf/view/load_pdf_view.dart';
import 'package:ulektz/ui/my_book/view/book_detail_view.dart';
import 'package:ulektz/ui/my_book/view/my_book_view.dart';
import 'package:ulektz/ui/my_book/view/my_publisher_book_view.dart';
import 'package:ulektz/ui/my_book/view/my_sub_book_view.dart';
import 'package:ulektz/ui/my_cart/view/my_cart_view.dart';
import 'package:ulektz/ui/my_orders/view/my_order_details_view.dart';
import 'package:ulektz/ui/my_orders/view/my_orders_view.dart';
import 'package:ulektz/ui/my_profile/view/accounts_view.dart';
import 'package:ulektz/ui/my_profile/view/add_or_modify_profile_education_view.dart';
import 'package:ulektz/ui/my_profile/view/add_or_modify_profile_experience_view.dart';
import 'package:ulektz/ui/my_profile/view/add_or_modify_profile_specialisations_view.dart';
import 'package:ulektz/ui/my_profile/view/modify_profile_headline_view.dart';
import 'package:ulektz/ui/my_profile/view/modify_profile_summary_view.dart';
import 'package:ulektz/ui/notification/view/transaction_list_view.dart';
import 'package:ulektz/ui/payment/view/payment_status_view.dart';
import 'package:ulektz/ui/payment/view/payment_view.dart';
import 'package:ulektz/ui/payment/view/wooPayment_view.dart';
import 'package:ulektz/ui/payment_field/view/payment_mandatory_view.dart';
import 'package:ulektz/ui/profile_view/view/profile_update_view_new.dart';
import 'package:ulektz/ui/profile_view/view/profile_view_new.dart';
import 'core/constants/route_const.dart';
import 'main.dart';

abstract class RouterViews {
  // ignore: missing_return
  static Route<dynamic> generateRoute(RouteSettings settings) {
    try {
      switch (settings.name) {
        case RoutePaths.MyProfile:
          return MaterialPageRoute(
              builder: (_) => ProfileViewNew(isBackArrow: true));

        case RoutePaths.AccountSettings:
          return MaterialPageRoute(builder: (_) => AccountSettingsView());

        case RoutePaths.Login:
          return MaterialPageRoute(builder: (_) => LoginView());

        case RoutePaths.Register:
          return MaterialPageRoute(builder: (_) => RegisterView());

        case RoutePaths.ForgotPassword:
          return MaterialPageRoute(builder: (_) => ForgotPasswordView());

        case RoutePaths.EmailVerify:
          return MaterialPageRoute(builder: (_) => EmailVerifyView());

        /*case RoutePaths.Home:
          BooksDashboardArguments booksDashboardArguments = settings.arguments;
          return MaterialPageRoute(builder: (_) => MainRoute(booksDashboardArguments: booksDashboardArguments));*/

        case RoutePaths.Home:
          return MaterialPageRoute(builder: (_) => MainRoute());

        case RoutePaths.ModifyProfileHeadline:
          ModifyHeadLineViewArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => ModifyProfileHeadlineView(arguments: arguments));

        case RoutePaths.RegisterComplete:
          bool forRegister = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => RegisterCompleteView(forRegister: forRegister));

        case RoutePaths.SetPassword:
          SetPasswordViewArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => SetPasswordView(arguments: arguments));

        case RoutePaths.ModifyProfileSummary:
          String summary = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => ModifyProfileSummaryView(summary: summary));

        case RoutePaths.AddOrModifyProfileSpecialisations:
          List<String> skillList = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => AddOrModifyProfileSpecialisationsView(
                  specialisationList: skillList));

        case RoutePaths.AddOrModifyProfileEducation:
          AddOrModifyEducationViewArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) =>
                  AddOrModifyProfileEducationView(arguments: arguments));

        case RoutePaths.AddOrModifyProfileExperience:
          AddOrModifyExperienceViewArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) =>
                  AddOrModifyProfileExperienceView(arguments: arguments));

        case RoutePaths.BookCartViewPage:
          return MaterialPageRoute(
              builder: (_) => MyCartView(isBackArrow: true));

        case RoutePaths.UpdateProfileView:
          EditMyProfileViewArguments editMyProfileViewArguments =
              settings.arguments;
          return MaterialPageRoute(
              builder: (_) => UpdateProfileViewNew(
                    editMyProfileViewArguments: editMyProfileViewArguments,
                  ));

        case RoutePaths.BookDetailViewPage:
          BookDetailViewArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => BookDetailView(arguments: arguments));

        case RoutePaths.MyBookViewPage:
          return MaterialPageRoute(
              builder: (_) => MyBookView(isBackArrow: true));

        case RoutePaths.OtpVerifyView:
          OtpVerifyViewArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => OtpVerifyView(arguments: arguments));

        case RoutePaths.MyPublisherBookViewPage:
          PublisherBookArguments screenArguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => MyPublisherBookView(arguments: screenArguments));

        case RoutePaths.MyOrders:
          return MaterialPageRoute(builder: (_) => MyOrdersView());

        case RoutePaths.Addresstype:
          return MaterialPageRoute(builder: (_) => AddressType());

        case RoutePaths.Billingaddres:
          return MaterialPageRoute(builder: (_) => BillingAddress());

        case RoutePaths.Shipingaddress:
          return MaterialPageRoute(builder: (_) => shipingaddress());

        case RoutePaths.MySubBookViewPage:
          SubBookArguments screenArguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => MySubBookView(arguments: screenArguments));

        case RoutePaths.MoreBookView:
          SeeMoreArguments seeMoreArguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => MoreBookView(arguments: seeMoreArguments));

        case RoutePaths.AddToCart:
          addCartArguments AddCartArguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => AddToCart(
                    arguments: AddCartArguments,
                  ));

        case RoutePaths.SelectCategory:
          categoryListArguments CategoryListArguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => CategoryList(
                    arguments: CategoryListArguments,
                  ));

        // case RoutePaths.SelectSubcatchild:
        //   final SubCatChildListArguments subCatChildListArgs = settings.arguments;
        //   return MaterialPageRoute(
        //     builder: (_) => SubCatChildList(arguments: subCatChildListArgs),
        //   );


        case RoutePaths.SelectSubcategory:
          subCategoryListArguments SubCategoryListArguments =
              settings.arguments;
          return MaterialPageRoute(
              builder: (_) =>
                  subcategoryList(arguments: SubCategoryListArguments));

        case RoutePaths.SelectBothcategory:
          bothCategoryListArguments BothCategoryListArguments =
              settings.arguments;
          return MaterialPageRoute(
              builder: (_) =>
                  CombinedView(arguments: BothCategoryListArguments));

        case RoutePaths.Help:
          return MaterialPageRoute(builder: (_) => HelpView());

        case RoutePaths.MyOrderDetails:
          MyOrderDetailsViewArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => MyOrdersDetailView(arguments: arguments));

        case RoutePaths.Accounts:
          return MaterialPageRoute(
              builder: (_) => AccountsView(isBackArrow: true));

        case RoutePaths.MyCheckoutView:
          return MaterialPageRoute(builder: (_) => MyCheckoutView());

        case RoutePaths.PaymentMandatoryFieldView:
          PaymentMandatoryFieldViewArguments fieldViewArguments =
              settings.arguments;
          return MaterialPageRoute(
              builder: (_) =>
                  PaymentMandatoryFieldView(arguments: fieldViewArguments));

        case RoutePaths.PaymentWebView:
          ProceedToPaymentViewArguments toPaymentViewArguments =
              settings.arguments;
          return MaterialPageRoute(
              builder: (_) => PaymentView(arguments: toPaymentViewArguments));

        case RoutePaths.WooPaymentView:
          return MaterialPageRoute(builder: (_) => woopayment());

        case RoutePaths.PaymentStatusView:
          String orderNumber = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => PaymentStatusView(
                    orderId: orderNumber,
                  ));

        case RoutePaths.HomeSearch:
          HomeSearchArguments searchType = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => HomeSearchView(arguments: searchType));

        case RoutePaths.ebookFilter:
          return MaterialPageRoute(builder: (_) => EbookFilterView());

        case RoutePaths.PickEbookCategoryKey:
          return MaterialPageRoute(builder: (_) => PickEbookCategoryKeyView());

        case RoutePaths.PickEbookKey:
          String searchKeyType = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => PickEbookKeyView(searchKeyType: searchKeyType));

        case RoutePaths.PaymentCheckout:
          return MaterialPageRoute(builder: (_) => MyCheckoutView());

        case RoutePaths.LoadPdf:
          LoadPdfViewArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => LoadPdfView(arguments: arguments));

        case RoutePaths.LoadEncryptedPdf:
          //LoadPdfViewArguments arguments = settings.arguments;
          LoadEncryptedPdfViewArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => LoadEncryptedPdfView(arguments: arguments));

        case RoutePaths.Epub:
          EpubViewArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => EpubView(arguments: arguments));

        case RoutePaths.FreeFlowEpub:
          FreeFlowEpubViewArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => FreeFlowEpubView(arguments: arguments));

        case RoutePaths.Notifications:
          String transactionType = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => NotificationsView(
                    transactionType: transactionType,
                  ));

        case RoutePaths.SearchBooksview:
          SearchArguments arguments = settings.arguments;
          return MaterialPageRoute(
              builder: (_) => SearchBooks(
                    arguments: arguments,
                  ));

        default:
          return MaterialPageRoute(
              builder: (_) => Scaffold(
                    body: Center(
                      child: Text('No route defined for ${settings.name}'),
                    ),
                  ));
      }
    } catch (e) {
      print(e);
    }
  }
}

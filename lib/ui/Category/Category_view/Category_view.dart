import 'package:flutter/material.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/ui/Category/Category_view/SubCatecoryView.dart';
import 'package:ulektz/ui/home_books/view/seeMore_Book_view.dart';
import 'package:ulektz/ui/home_books/view_model/home_books_view_model.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/product_category.dart';

class CategoryList extends StatefulWidget {
  final categoryListArguments arguments;
  CategoryList({this.arguments});

  @override
  State<CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends State<CategoryList> {
  @override
  void initState() {
    // TODO: implement initState

    super.initState();
  }

  bool subcategoryVisible = false;
  //HomeBooksViewModel homeBooksViewModel = HomeBooksViewModel();
  wooComApiHandler WooComApiHandler = wooComApiHandler();
  List subChildList = [];
  int categoryCurrentPage = 1;
  bool categoryLoder=true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0.5,
        leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back_ios_outlined)),
        title: Text(
          "Select Category",
          style: TextStyle(color: Colors.black87),
        ),
      ),
      body: ListView.separated(
        itemCount: widget.arguments.SubcategoryList.length,
        shrinkWrap: true,
        physics: ClampingScrollPhysics(),
        itemBuilder: (context, index) {
          return ListTile(
            onTap: (){
              setState(() {
                categoryLoder=false;
              });
              widget.arguments.SubcategoryList[index].display
                  .toLowerCase()
                  .contains("default")
                  ? WooComApiHandler.getcategoryProduct(
                  categoryId: widget.arguments.SubcategoryList[index].id
                      .toString(),
                  currentPage: categoryCurrentPage)
                  .then((value) {
                setState(() {
                  categoryLoder=true;
                });
                Navigator.pushNamed(
                    context, RoutePaths.MoreBookView,
                    arguments: SeeMoreArguments(
                      id: widget.arguments.SubcategoryList[index].id,
                      title: widget.arguments.SubcategoryList[index].name,
                      list1: WooComApiHandler.categoryProduct,
                    ));
              }
                 )
                  : null;

              widget.arguments.SubcategoryList[index].display
                  .toLowerCase()
                  .contains("subcategories")
                  ? WooComApiHandler.getCategoryList(
                  widget.arguments.SubcategoryList[index].id)
                  .then((value) {
                setState(() {
                  categoryLoder=true;
                });
                Navigator.pushNamed(context, RoutePaths.SelectSubcategory,
                    arguments: subCategoryListArguments(
                        WooComApiHandler.ParentcategoryList));
                // Navigator.pushNamed(context,RoutePaths.SelectCategory,
                //     arguments: categoryListArguments(homeBooksViewModel.ParentcategoryList)
                //);
              })
                  : Container();

              // widget.arguments.SubcategoryList[index].display
              //     .toLowerCase()
              //     .contains("both")
              //     ? WooComApiHandler.getCategoryList(
              //     widget.arguments.SubcategoryList[index].id)
              //     .then((value) {
              //   setState(() {
              //     categoryLoder=true;
              //   });
              //   Navigator.pushNamed(context, RoutePaths.SelectSubcategory,
              //       arguments: subCategoryListArguments(
              //           WooComApiHandler.ParentcategoryList));
              //   // Navigator.pushNamed(context,RoutePaths.SelectCategory,
              //   //     arguments: categoryListArguments(homeBooksViewModel.ParentcategoryList)
              //   //);
              // })
              //     : Container();

              widget.arguments.SubcategoryList[index].display
                  .toLowerCase()
                  .contains("both")
                  ? WooComApiHandler.getCategoryList(
                widget.arguments.SubcategoryList[index].id,
              ).then((categoryListResult) {
                // After fetching categories, now fetch products
                WooComApiHandler.getcategoryProduct(
                  categoryId: widget.arguments.SubcategoryList[index].id.toString(),
                  currentPage: categoryCurrentPage,
                ).then((productListResult) {
                  setState(() {
                    categoryLoder = true;
                  });

                  // Navigate to SelectSubcategory
                  Navigator.pushNamed(
                    context,
                    RoutePaths.SelectSubcategory,
                    arguments: subCategoryListArguments(
                      WooComApiHandler.ParentcategoryList,
                    ),
                  ).then((_) {
                    // Then navigate to MoreBookView
                    Navigator.pushNamed(
                      context,
                      RoutePaths.MoreBookView,
                      arguments: SeeMoreArguments(
                        id: widget.arguments.SubcategoryList[index].id,
                        title: widget.arguments.SubcategoryList[index].name,
                        list1: WooComApiHandler.categoryProduct,
                      ),
                    );
                  });
                }).catchError((e) {
                  debugPrint('Error fetching products: $e');
                });
              }).catchError((e) {
                debugPrint('Error fetching categories: $e');
              })
                  : Container();


            },
            trailing: widget.arguments.SubcategoryList[index].display
                    .contains("subcategories")
                ? Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.black87,
                    size: 20,
                  )
                : SizedBox(
                    height: 0,
                    width: 0,
                  ),
            enabled: categoryLoder,
            title: Text(
              widget.arguments.SubcategoryList[index].name,
              //category[index]['id'],
              style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500),
            ),
            // subtitle: Text('hlo'),
          );
        },
        separatorBuilder: (context, index) {
          return Divider(
            thickness: 1.5,
            color: Colors.grey[300],
          );
        },
      ),
    );
  }
}

Widget getcategorylist(int id, wooComApiHandler WooComApihandler) {
  WooComApihandler.getCategoryList(id);
  return ListView.builder(
    shrinkWrap: true,
    itemCount: 2,
    itemBuilder: (BuildContext context, int index) {
      return Text(WooComApihandler.ParentcategoryList[index].name);
    },
  );
}

class categoryListArguments {
  List<WooProductCategory> SubcategoryList;
  categoryListArguments(this.SubcategoryList);
}

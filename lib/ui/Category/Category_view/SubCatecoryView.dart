import 'package:flutter/material.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/ui/home_books/view/seeMore_Book_view.dart';
import 'package:ulektz/ui/home_books/view_model/home_books_view_model.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/product_category.dart';

class subcategoryList extends StatefulWidget {
  final subCategoryListArguments arguments;
  subcategoryList({this.arguments});

  @override
  State<subcategoryList> createState() => _subcategoryListState();
}

class _subcategoryListState extends State<subcategoryList> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  //HomeBooksViewModel homeBooksViewModel = HomeBooksViewModel();
  wooComApiHandler WooComApiHandler = wooComApiHandler();
  int categoryCurrentPage = 1;
  bool categoryLoder=true;
  bool bottomSheetcategoryLoder=true;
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
        itemCount: widget.arguments.SubChildcategoryList.length,
        itemBuilder: (context, index) {
          return Column(
            children: [
              ListTile(

                enabled: categoryLoder,
                title: Text(widget.arguments.SubChildcategoryList[index].name,
                    style:
                        TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500)),
                trailing: widget.arguments.SubChildcategoryList[index].display
                        .contains("subcategories")
                    ? Icon(
                        Icons.arrow_forward_ios,
                        size: 20,
                        color: Colors.black87,
                      )
                    : SizedBox(
                        height: 0,
                        width: 0,
                      ),
                onTap: () {
                  setState(() {
                    categoryLoder=false;
                  });
                  widget.arguments.SubChildcategoryList[index].display
                          .toLowerCase()
                          .contains("default")
                      ? WooComApiHandler.getcategoryProduct(
                              categoryId: widget
                                  .arguments.SubChildcategoryList[index].id
                                  .toString(),
                              currentPage: categoryCurrentPage)
                          .then((value) {
                    setState(() {
                      categoryLoder=true;
                    });
                    Navigator.pushNamed(
                        context, RoutePaths.MoreBookView,
                        arguments: SeeMoreArguments(
                          id: widget
                              .arguments.SubChildcategoryList[index].id,
                          title: widget
                              .arguments.SubChildcategoryList[index].name,
                          list1: WooComApiHandler.categoryProduct,
                        ));
                  }
                      )
                      : null;

                  widget.arguments.SubChildcategoryList[index].display
                          .toLowerCase()
                          .contains("subcategories")
                      ? WooComApiHandler.getCategoryList(
                              widget.arguments.SubChildcategoryList[index].id)
                          .then((value) {
                    setState(() {
                      categoryLoder=true;
                    });
                          showcategories('Choose Category',
                              WooComApiHandler.ParentcategoryList);
                          // Navigator.pushNamed(context,RoutePaths.SelectCategory,
                          //     arguments: subCategoryListArguments(WooComApiHandler.ParentcategoryList)
                          // );
                        })
                      : Container();

                  widget.arguments.SubChildcategoryList[index].display
                      .toLowerCase()
                      .contains("both")
                      ? WooComApiHandler.getCategoryList(
                      widget.arguments.SubChildcategoryList[index].id,
                  ).then((categoryListResult) {
                    // After fetching categories, now fetch products
                    WooComApiHandler.getcategoryProduct(
                      categoryId: widget.arguments.SubChildcategoryList[index].id.toString(),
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
                          id: widget.arguments.SubChildcategoryList[index].id,
                          title: widget.arguments.SubChildcategoryList[index].name,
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
              ),
            ],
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

  showcategories(String title, List<WooProductCategory> subchildList) {
    return showCustomBottomSheet(
      context: context,
      child:StatefulBuilder(builder: (BuildContext context, StateSetter setState) {
     return   Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 20),
              child: Text(
                title,
                style: TextStyle(
                    color: Colors.black87,
                    fontSize: 20,
                    fontWeight: FontWeight.w500),
              ),
            ),
            Column(
              children: [
                Container(
                  height: 0.5,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.5),
                    // boxShadow: [
                    //   BoxShadow(
                    //     color: Colors.black87.withOpacity(0.5),
                    //     spreadRadius: 0.5,
                    //     blurRadius: 1.5,
                    //     offset: Offset(0, 0), // changes position of shadow
                    //   ),
                    // ],
                  ),
                ),
                Container(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      children: [
                        subchildList.length > 0
                            ? ListView.separated(
                          itemCount: subchildList.length,
                          shrinkWrap: true,
                          physics: ClampingScrollPhysics(),
                          itemBuilder: (context, index) {
                            return ListTile(
                              onTap: (){
                                setState(() {
                                  bottomSheetcategoryLoder=false;
                                });
                                subchildList[index]
                                    .display
                                    .toLowerCase()
                                    .contains("default")
                                    ? WooComApiHandler.getcategoryProduct(
                                    categoryId: subchildList[index]
                                        .id
                                        .toString(),
                                    currentPage:
                                    categoryCurrentPage)
                                    .then((value) {
                                  setState(() {
                                    bottomSheetcategoryLoder=true;
                                  });
                                  Navigator.pushNamed(context,
                                      RoutePaths.MoreBookView,
                                      arguments: SeeMoreArguments(
                                        id: subchildList[index]
                                            .id,
                                        title: subchildList[index]
                                            .name,
                                        list1: WooComApiHandler
                                            .categoryProduct,
                                      ));
                                }
                                )
                                    : null;

                                subchildList[index]
                                    .display
                                    .toLowerCase()
                                    .contains("subcategories")
                                    ? WooComApiHandler.getCategoryList(subchildList[index].id)

                                    .then((value) {
                                  setState(() {
                                    bottomSheetcategoryLoder=true;
                                  });
                                  Navigator.pushNamed(context, RoutePaths.SelectSubcategory,
                                      arguments: subCategoryListArguments(
                                          WooComApiHandler.ParentcategoryList));
                                }
                                )
                                    : null;

                                subchildList[index].display.toLowerCase().contains("both")
                                    ? WooComApiHandler.getCategoryList(subchildList[index].id).then((categoryListResult) {
                                  WooComApiHandler.getcategoryProduct(
                                    categoryId: subchildList[index].id.toString(),
                                    currentPage: categoryCurrentPage,
                                  ).then((productListResult) {
                                    setState(() {
                                      bottomSheetcategoryLoder = true;
                                    });

                                    // First navigate to subcategory screen
                                    Navigator.pushNamed(
                                      context,
                                      RoutePaths.SelectSubcategory,
                                      arguments: subCategoryListArguments(
                                        WooComApiHandler.ParentcategoryList,
                                      ),
                                    ).then((_) {
                                      // Then navigate to book list screen
                                      Navigator.pushNamed(
                                        context,
                                        RoutePaths.MoreBookView,
                                        arguments: SeeMoreArguments(
                                          id: subchildList[index].id,
                                          title: subchildList[index].name,
                                          list1: WooComApiHandler.categoryProduct,
                                        ),
                                      );
                                    });
                                  }).catchError((e) {
                                    debugPrint("Error fetching products: $e");
                                  });
                                }).catchError((e) {
                                  debugPrint("Error fetching categories: $e");
                                })
                                    : null;

                              },
                              title: Text(
                                subchildList[index].name,
                                style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.w500),
                              ),
                              enabled: bottomSheetcategoryLoder,
                              trailing: subchildList[index]
                                  .display
                                  .contains("subcategories")
                                  ? Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.black87,
                                size: 20,
                              )
                                  : Text(""),
                            );
                          },
                          separatorBuilder: (context, index) {
                            return Divider(
                              thickness: 1.5,
                              color: Colors.grey[300],
                            );
                          },
                        )
                            : Container(),
                        SizedBox(
                          height: 10,
                        )
                      ],
                    ),
                  ),
                )
              ],
            )
          ],
        );
      })

    );
  }
}

class subCategoryListArguments {
  List<WooProductCategory> SubChildcategoryList;
  subCategoryListArguments(this.SubChildcategoryList);
}

//package com.aeldata.ulektz.flutterPdfView;
//
//import android.content.Context;
//import android.net.Uri;
//import android.view.View;
//
//import com.aeldata.ulektz.flutterPdfView.pdfviewer.PDFView;
//import com.aeldata.ulektz.flutterPdfView.pdfviewer.link.LinkHandler;
//import com.aeldata.ulektz.flutterPdfView.pdfviewer.listener.OnErrorListener;
//import com.aeldata.ulektz.flutterPdfView.pdfviewer.listener.OnPageChangeListener;
//import com.aeldata.ulektz.flutterPdfView.pdfviewer.listener.OnPageErrorListener;
//import com.aeldata.ulektz.flutterPdfView.pdfviewer.listener.OnRenderListener;
//import com.aeldata.ulektz.flutterPdfView.pdfviewer.util.Constants;
//import com.aeldata.ulektz.flutterPdfView.pdfviewer.util.FitPolicy;
//
//import java.io.File;
//import java.util.HashMap;
//import java.util.Map;
//
//import io.flutter.plugin.common.BinaryMessenger;
//import io.flutter.plugin.common.MethodCall;
//import io.flutter.plugin.common.MethodChannel;
//import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
//import io.flutter.plugin.common.MethodChannel.Result;
//import io.flutter.plugin.platform.PlatformView;
//
////import com.github.barteksc.pdfviewer.PDFView;
////import com.github.barteksc.pdfviewer.link.LinkHandler;
////import com.github.barteksc.pdfviewer.util.Constants;
////import com.github.barteksc.pdfviewer.util.FitPolicy;
////import io.endigo.plugins.pdfviewflutter.DefaultScrollHandle;
//
//public class FlutterPDFView implements PlatformView, MethodCallHandler {
//    private final PDFView pdfView;
//    //private final SwipeDetectorWithPdf pdfView;
//    private final MethodChannel methodChannel;
//    private final LinkHandler linkHandler;
//    static float x1, x2;
//
//    @SuppressWarnings("unchecked")
//    FlutterPDFView(Context context, BinaryMessenger messenger, int id, Map<String, Object> params) {
//        //pdfView = new SwipeDetectorWithPdf(context, null);
//        final boolean preventLinkNavigation = getBoolean(params, "preventLinkNavigation");
//
//        methodChannel = new MethodChannel(messenger, "ulektz/pdfview_" + id);
//        methodChannel.setMethodCallHandler(this);
//
//        pdfView = new PDFView(context, null, methodChannel);
//
//        linkHandler = new PDFLinkHandler(context, pdfView, methodChannel, preventLinkNavigation);
//
//        if (params.containsKey("filePath")) {
//            String filePath = (String) params.get("filePath");
//
//            Constants.PRELOAD_OFFSET = 3;
//
//            pdfView.fromUri(getURI(filePath))
//                    .enableSwipe(getBoolean(params, "enableSwipe"))
//                    .swipeHorizontal(getBoolean(params, "swipeHorizontal"))
//                    .password(getString(params, "password"))
//                    .nightMode(getBoolean(params, "nightMode"))
//                    .autoSpacing(getBoolean(params, "autoSpacing"))
//                    //.scrollHandle(new DefaultScrollHandle(context))
//                    .pageFling(getBoolean(params, "pageFling"))
//                    .pageSnap(getBoolean(params, "pageSnap"))
//                    .pageFitPolicy(getFitPolicy(params))
//                    .enableAnnotationRendering(true)
//                    .linkHandler(linkHandler).
//                    enableAntialiasing(false)
//                    // .fitEachPage(getBoolean(params,"fitEachPage"))
//                    .onPageChange(new OnPageChangeListener() {
//                        @Override
//                        public void onPageChanged(int page, int total) {
//                            Map<String, Object> args = new HashMap<>();
//                            args.put("page", page);
//                            args.put("total", total);
//                            methodChannel.invokeMethod("onPageChanged", args);
//                        }
//                    }).onError(new OnErrorListener() {
//                        @Override
//                        public void onError(Throwable t) {
//                            Map<String, Object> args = new HashMap<>();
//                            args.put("error", t.toString());
//                            methodChannel.invokeMethod("onError", args);
//                        }
//                    }).onPageError(new OnPageErrorListener() {
//                        @Override
//                        public void onPageError(int page, Throwable t) {
//                            Map<String, Object> args = new HashMap<>();
//                            args.put("page", page);
//                            args.put("error", t.toString());
//                            methodChannel.invokeMethod("onPageError", args);
//                        }
//                    }).onRender(new OnRenderListener() {
//                        @Override
//                        public void onInitiallyRendered(int pages) {
//                            Map<String, Object> args = new HashMap<>();
//                            args.put("pages", pages);
//                            methodChannel.invokeMethod("onRender", args);
//                        }
//                    }).enableDoubletap(true).defaultPage(getInt(params, "defaultPage")).load();
//
//            final Context context1 = context;
//            /*pdfView.setOnTouchListener(new OnSwipeTouchListener(context) {
//                public void onSwipeTop() {
//                    Toast.makeText(context1, "top", Toast.LENGTH_SHORT).show();
//                }
//                public void onSwipeRight() {
//                    Toast.makeText(context1, "right", Toast.LENGTH_SHORT).show();
//                }
//                public void onSwipeLeft() {
//                    Toast.makeText(context1, "left", Toast.LENGTH_SHORT).show();
//                }
//                public void onSwipeBottom() {
//                    Toast.makeText(context1, "bottom", Toast.LENGTH_SHORT).show();
//                }
//
//            });*/
//
//            final int MIN_DISTANCE = 150;
//            /*pdfView.setOnTouchListener(new View.OnTouchListener() {
//
//                @Override
//                public boolean onTouch(View v, MotionEvent event) {
//
//                    switch(event.getAction())
//                    {
//                        case MotionEvent.ACTION_DOWN:
//                            x1 = event.getX();
//                            break;
//                        case MotionEvent.ACTION_UP:
//                            x2 = event.getX();
//                            float deltaX = x2 - x1;
//
//                            if (Math.abs(deltaX) > MIN_DISTANCE)
//                            {
//                                // Left to Right swipe action
//                                if (x2 > x1)
//                                {
//                                    Toast.makeText(context1, "Left to Right swipe [Next]", Toast.LENGTH_SHORT).show ();
//                                }
//
//                                // Right to left swipe action
//                                else
//                                {
//                                    Toast.makeText(context1, "Right to Left swipe [Previous]", Toast.LENGTH_SHORT).show ();
//                                }
//
//                            }
//                            else
//                            {
//                                // consider as something else - a screen tap for example
//                            }
//                            break;
//                    }
//                    return super.onTouchEvent(event);
//                }
//            });*/
//
//            /*new SwipeDetectorWithPdf(pdfView).setOnSwipeListener(new SwipeDetectorWithPdf.onSwipeEvent() {
//                @Override
//                public void SwipeEventDetected(View v, SwipeDetectorWithPdf.SwipeTypeEnum swipeType) {
//                    if(swipeType== SwipeDetectorWithPdf.SwipeTypeEnum.LEFT_TO_RIGHT) {
//                        //getActivity().onBackPressed();
//                        Toast.makeText(context1, "LEFT_TO_RIGHT", Toast.LENGTH_SHORT).show();
//                    }else if(swipeType== SwipeDetectorWithPdf.SwipeTypeEnum.RIGHT_TO_LEFT) {
//                        Toast.makeText(context1, "RIGHT_TO_LEFT", Toast.LENGTH_SHORT).show();
//                    }
//                }
//            });*/
//
//            /* pdfView.setOnSwipeListener(new SwipeDetectorWithPdf.onSwipeEvent() {
//                 @Override
//                 public void SwipeEventDetected(View v, SwipeDetectorWithPdf.SwipeTypeEnum swipeType) {
//                     if(swipeType==SwipeDetectorWithPdf.SwipeTypeEnum.LEFT_TO_RIGHT) {
//                         //getActivity().onBackPressed();
//                         Toast.makeText(context1, "LEFT_TO_RIGHT", Toast.LENGTH_SHORT).show();
//                     }else if(swipeType==SwipeDetectorWithPdf.SwipeTypeEnum.RIGHT_TO_LEFT) {
//                         Toast.makeText(context1, "RIGHT_TO_LEFT", Toast.LENGTH_SHORT).show();
//                     }
//                 }
//            });*/
//            pdfView.zoomTo(1.75f);
//        }
//    }
//
//    @Override
//    public View getView() {
//        return pdfView;
//    }
//
//    @Override
//    public void onMethodCall(MethodCall methodCall, Result result) {
//        switch (methodCall.method) {
//            case "pageCount":
//                getPageCount(result);
//                break;
//            case "currentPage":
//                getCurrentPage(result);
//                break;
//            case "setPage":
//                setPage(methodCall, result);
//                break;
//            case "updateSettings":
//                updateSettings(methodCall, result);
//                break;
//            case "setZoom":
//                setZoom(methodCall, result);
//                break;
//            default:
//                result.notImplemented();
//                break;
//        }
//    }
//
//    void setZoom(MethodCall call, Result result){
//        int level = (int) call.argument("zoomLevel");
//        //pdfView.zoomTo((float) level);
//        pdfView.zoomTo(1.75f);
//        result.success(true);
//    }
//
//    void getPageCount(Result result) {
//        result.success(pdfView.getPageCount());
//    }
//
//    void getCurrentPage(Result result) {
//        result.success(pdfView.getCurrentPage());
//    }
//
//    void setPage(MethodCall call, Result result) {
//        if (call.argument("page") != null) {
//            int page = (int) call.argument("page");
//            pdfView.jumpTo(page);
//        }
//
//        result.success(true);
//    }
//
//    @SuppressWarnings("unchecked")
//    private void updateSettings(MethodCall methodCall, Result result) {
//        applySettings((Map<String, Object>) methodCall.arguments);
//        result.success(null);
//    }
//
//    private void applySettings(Map<String, Object> settings) {
//        for (String key : settings.keySet()) {
//            switch (key) {
//                case "enableSwipe":
//                    pdfView.setSwipeEnabled(getBoolean(settings, key));
//                    break;
//                case "nightMode":
//                    pdfView.setNightMode(getBoolean(settings, key));
//                    break;
//                case "pageFling":
//                    pdfView.setPageFling(getBoolean(settings, key));
//                    break;
//                case "pageSnap":
//                    pdfView.setPageSnap(getBoolean(settings, key));
//                    break;
//                case "preventLinkNavigation":
//                    final PDFLinkHandler plh = (PDFLinkHandler) this.linkHandler;
//                    plh.setPreventLinkNavigation(getBoolean(settings, key));
//                    break;
//                default:
//                    throw new IllegalArgumentException("Unknown PDFView setting: " + key);
//            }
//        }
//    }
//
//    @Override
//    public void dispose() {
//        methodChannel.setMethodCallHandler(null);
//    }
//
//    boolean getBoolean(Map<String, Object> params, String key) {
//        return params.containsKey(key) ? (boolean) params.get(key) : false;
//    }
//
//    String getString(Map<String, Object> params, String key) {
//        return params.containsKey(key) ? (String) params.get(key) : "";
//    }
//
//    int getInt(Map<String, Object> params, String key) {
//        return params.containsKey(key) ? (int) params.get(key) : 0;
//    }
//
//    FitPolicy getFitPolicy(Map<String, Object> params) {
//        String fitPolicy = getString(params, "fitPolicy");
//        switch (fitPolicy) {
//            case "FitPolicy.WIDTH":
//                return FitPolicy.WIDTH;
//            case "FitPolicy.HEIGHT":
//                return FitPolicy.HEIGHT;
//            case "FitPolicy.BOTH":
//            default:
//                return FitPolicy.BOTH;
//        }
//    }
//
//    private Uri getURI(final String uri) {
//        Uri parsed = Uri.parse(uri);
//
//        if (parsed.getScheme() == null || parsed.getScheme().isEmpty()) {
//            return Uri.fromFile(new File(uri));
//        }
//        return parsed;
//    }
//
//}

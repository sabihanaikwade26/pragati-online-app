///**
// * Copyright 2016 Bartosz Schiller
// * <p/>
// * Licensed under the Apache License, Version 2.0 (the "License");
// * you may not use this file except in compliance with the License.
// * You may obtain a copy of the License at
// * <p/>
// * http://www.apache.org/licenses/LICENSE-2.0
// * <p/>
// * Unless required by applicable law or agreed to in writing, software
// * distributed under the License is distributed on an "AS IS" BASIS,
// * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// * See the License for the specific language governing permissions and
// * limitations under the License.
// */
//package com.aeldata.ulektz.flutterPdfView.pdfviewer;
//
//import android.graphics.PointF;
//import android.graphics.RectF;
//import android.util.Log;
//import android.view.GestureDetector;
//import android.view.MotionEvent;
//import android.view.ScaleGestureDetector;
//import android.view.View;
//
//import com.shockwave.pdfium.PdfDocument;
//import com.shockwave.pdfium.util.SizeF;
//import com.aeldata.ulektz.flutterPdfView.pdfviewer.model.LinkTapEvent;
//import com.aeldata.ulektz.flutterPdfView.pdfviewer.scroll.ScrollHandle;
//import com.aeldata.ulektz.flutterPdfView.pdfviewer.util.SnapEdge;
//
//import static com.aeldata.ulektz.flutterPdfView.pdfviewer.util.Constants.Pinch.MAXIMUM_ZOOM;
//import static com.aeldata.ulektz.flutterPdfView.pdfviewer.util.Constants.Pinch.MINIMUM_ZOOM;
//
////import com.github.barteksc.pdfviewer.model.LinkTapEvent;
////import com.github.barteksc.pdfviewer.scroll.ScrollHandle;
////import com.github.barteksc.pdfviewer.util.SnapEdge;
////import static com.github.barteksc.pdfviewer.util.Constants.Pinch.MAXIMUM_ZOOM;
////import static com.github.barteksc.pdfviewer.util.Constants.Pinch.MINIMUM_ZOOM;
//
///**
// * This Manager takes care of moving the PDFView,
// * set its zoom track user actions.
// */
//class DragPinchManager implements GestureDetector.OnGestureListener, GestureDetector.OnDoubleTapListener, ScaleGestureDetector.OnScaleGestureListener, View.OnTouchListener {
//
//    private PDFView pdfView;
//    private AnimationManager animationManager;
//
//    private GestureDetector gestureDetector;
//    private ScaleGestureDetector scaleGestureDetector;
//
//    private boolean scrolling = false;
//    private boolean scaling = false;
//    private boolean enabled = false;
//    final int MIN_DISTANCE = 150;
//    static float x1, x2;
//
//    DragPinchManager(PDFView pdfView, AnimationManager animationManager) {
//        this.pdfView = pdfView;
//        this.animationManager = animationManager;
//        gestureDetector = new GestureDetector(pdfView.getContext(), this);
//        scaleGestureDetector = new ScaleGestureDetector(pdfView.getContext(), this);
//        pdfView.setOnTouchListener(this);
//    }
//
//    void enable() {
//        enabled = true;
//    }
//
//    void disable() {
//        enabled = false;
//    }
//
//    void disableLongpress() {
//        gestureDetector.setIsLongpressEnabled(false);
//    }
//
//    @Override
//    public boolean onSingleTapConfirmed(MotionEvent e) {
//        boolean onTapHandled = pdfView.callbacks.callOnTap(e);
//        boolean linkTapped = checkLinkTapped(e.getX(), e.getY());
//        if (!onTapHandled && !linkTapped) {
//            ScrollHandle ps = pdfView.getScrollHandle();
//            if (ps != null && !pdfView.documentFitsView()) {
//                if (!ps.shown()) {
//                    ps.show();
//                } else {
//                    ps.hide();
//                }
//            }
//        }
//        pdfView.performClick();
//        return true;
//    }
//
//    private boolean checkLinkTapped(float x, float y) {
//        PdfFile pdfFile = pdfView.pdfFile;
//        if (pdfFile == null) {
//            return false;
//        }
//        float mappedX = -pdfView.getCurrentXOffset() + x;
//        float mappedY = -pdfView.getCurrentYOffset() + y;
//        int page = pdfFile.getPageAtOffset(pdfView.isSwipeVertical() ? mappedY : mappedX, pdfView.getZoom());
//        SizeF pageSize = pdfFile.getScaledPageSize(page, pdfView.getZoom());
//        int pageX, pageY;
//        if (pdfView.isSwipeVertical()) {
//            pageX = (int) pdfFile.getSecondaryPageOffset(page, pdfView.getZoom());
//            pageY = (int) pdfFile.getPageOffset(page, pdfView.getZoom());
//        } else {
//            pageY = (int) pdfFile.getSecondaryPageOffset(page, pdfView.getZoom());
//            pageX = (int) pdfFile.getPageOffset(page, pdfView.getZoom());
//        }
//        for (PdfDocument.Link link : pdfFile.getPageLinks(page)) {
//            RectF mapped = pdfFile.mapRectToDevice(page, pageX, pageY, (int) pageSize.getWidth(),
//                    (int) pageSize.getHeight(), link.getBounds());
//            mapped.sort();
//            if (mapped.contains(mappedX, mappedY)) {
//                pdfView.callbacks.callLinkHandler(new LinkTapEvent(x, y, mappedX, mappedY, mapped, link));
//                return true;
//            }
//        }
//        return false;
//    }
//
//    private void startPageFling(MotionEvent downEvent, MotionEvent ev, float velocityX, float velocityY) {
//        if (!checkDoPageFling(velocityX, velocityY)) {
//            return;
//        }
//
//        int direction;
//        if (pdfView.isSwipeVertical()) {
//            direction = velocityY > 0 ? -1 : 1;
//        } else {
//            direction = velocityX > 0 ? -1 : 1;
//        }
//        // get the focused page during the down event to ensure only a single page is changed
//        float delta = pdfView.isSwipeVertical() ? ev.getY() - downEvent.getY() : ev.getX() - downEvent.getX();
//        float offsetX = pdfView.getCurrentXOffset() - delta * pdfView.getZoom();
//        float offsetY = pdfView.getCurrentYOffset() - delta * pdfView.getZoom();
//        int startingPage = pdfView.findFocusPage(offsetX, offsetY);
//        int targetPage = Math.max(0, Math.min(pdfView.getPageCount() - 1, startingPage + direction));
//
//        SnapEdge edge = pdfView.findSnapEdge(targetPage);
//        float offset = pdfView.snapOffsetForPage(targetPage, edge);
//        animationManager.startPageFlingAnimation(-offset);
//    }
//
//    @Override
//    public boolean onDoubleTap(MotionEvent e) {
//        if (!pdfView.isDoubletapEnabled()) {
//            return false;
//        }
//
//        if (pdfView.getZoom() < pdfView.getMidZoom()) {
//            pdfView.zoomWithAnimation(e.getX(), e.getY(), pdfView.getMidZoom());
//        } else if (pdfView.getZoom() < pdfView.getMaxZoom()) {
//            pdfView.zoomWithAnimation(e.getX(), e.getY(), pdfView.getMaxZoom());
//        } else {
//            pdfView.resetZoomWithAnimation();
//        }
//        return true;
//    }
//
//    @Override
//    public boolean onDoubleTapEvent(MotionEvent e) {
//        return false;
//    }
//
//    @Override
//    public boolean onDown(MotionEvent e) {
//        animationManager.stopFling();
//        return true;
//    }
//
//    @Override
//    public void onShowPress(MotionEvent e) {
//
//    }
//
//    @Override
//    public boolean onSingleTapUp(MotionEvent e) {
//        return false;
//    }
//
//    @Override
//    public boolean onScroll(MotionEvent e1, MotionEvent e2, float distanceX, float distanceY) {
//        scrolling = true;
//        if (pdfView.isZooming() || pdfView.isSwipeEnabled()) {
//            pdfView.moveRelativeTo(-distanceX, -distanceY);
//        }
//        if (!scaling || pdfView.doRenderDuringScale()) {
//            pdfView.loadPageByOffset();
//        }
//        return true;
//    }
//
//    private void onScrollEnd(MotionEvent event) {
//        pdfView.loadPages();
//        hideHandle();
//        if (!animationManager.isFlinging()) {
//            pdfView.performPageSnap();
//        }
//    }
//
//    @Override
//    public void onLongPress(MotionEvent e) {
//        pdfView.callbacks.callOnLongPress(e);
//    }
//
//    @Override
//    public boolean onFling(MotionEvent e1, MotionEvent e2, float velocityX, float velocityY) {
//        Log.e("DragPinchManager", "onFling STEP 1");
//        if (!pdfView.isSwipeEnabled()) {
//            return false;
//        }
//        Log.e("DragPinchManager", "onFling STEP 2");
//        if (pdfView.isPageFlingEnabled()) {
//            if (pdfView.pageFillsScreen()) {
//                onBoundedFling(velocityX, velocityY);
//            } else {
//                startPageFling(e1, e2, velocityX, velocityY);
//            }
//            return true;
//        }
//        Log.e("DragPinchManager", "onFling STEP 3");
//
//        int xOffset = (int) pdfView.getCurrentXOffset();
//        int yOffset = (int) pdfView.getCurrentYOffset();
//
//        Log.e("DragPinchManager", "onFling STEP 4");
//        float minX, minY;
//        PdfFile pdfFile = pdfView.pdfFile;
//        if (pdfView.isSwipeVertical()) {
//            Log.e("DragPinchManager", "onFling STEP 5");
//            minX = -(pdfView.toCurrentScale(pdfFile.getMaxPageWidth()) - pdfView.getWidth());
//            minY = -(pdfFile.getDocLen(pdfView.getZoom()) - pdfView.getHeight());
//        } else {
//            Log.e("DragPinchManager", "onFling STEP 6");
//            minX = -(pdfFile.getDocLen(pdfView.getZoom()) - pdfView.getWidth());
//            minY = -(pdfView.toCurrentScale(pdfFile.getMaxPageHeight()) - pdfView.getHeight());
//        }
//        Log.e("DragPinchManager", "onFling STEP 7");
//
//        animationManager.startFlingAnimation(xOffset, yOffset, (int) (velocityX), (int) (velocityY),
//                (int) minX, 0, (int) minY, 0);
//        return true;
//    }
//
//    private void onBoundedFling(float velocityX, float velocityY) {
//        int xOffset = (int) pdfView.getCurrentXOffset();
//        int yOffset = (int) pdfView.getCurrentYOffset();
//
//        PdfFile pdfFile = pdfView.pdfFile;
//
//        float pageStart = -pdfFile.getPageOffset(pdfView.getCurrentPage(), pdfView.getZoom());
//        float pageEnd = pageStart - pdfFile.getPageLength(pdfView.getCurrentPage(), pdfView.getZoom());
//        float minX, minY, maxX, maxY;
//        if (pdfView.isSwipeVertical()) {
//            minX = -(pdfView.toCurrentScale(pdfFile.getMaxPageWidth()) - pdfView.getWidth());
//            minY = pageEnd + pdfView.getHeight();
//            maxX = 0;
//            maxY = pageStart;
//        } else {
//            minX = pageEnd + pdfView.getWidth();
//            minY = -(pdfView.toCurrentScale(pdfFile.getMaxPageHeight()) - pdfView.getHeight());
//            maxX = pageStart;
//            maxY = 0;
//        }
//
//        animationManager.startFlingAnimation(xOffset, yOffset, (int) (velocityX), (int) (velocityY),
//                (int) minX, (int) maxX, (int) minY, (int) maxY);
//    }
//
//    @Override
//    public boolean onScale(ScaleGestureDetector detector) {
//        float dr = detector.getScaleFactor();
//        float wantedZoom = pdfView.getZoom() * dr;
//        float minZoom = Math.min(MINIMUM_ZOOM, pdfView.getMinZoom());
//        float maxZoom = Math.min(MAXIMUM_ZOOM, pdfView.getMaxZoom());
//        if (wantedZoom < minZoom) {
//            dr = minZoom / pdfView.getZoom();
//        } else if (wantedZoom > maxZoom) {
//            dr = maxZoom / pdfView.getZoom();
//        }
//        pdfView.zoomCenteredRelativeTo(dr, new PointF(detector.getFocusX(), detector.getFocusY()));
//        return true;
//    }
//
//    @Override
//    public boolean onScaleBegin(ScaleGestureDetector detector) {
//        scaling = true;
//        return true;
//    }
//
//    @Override
//    public void onScaleEnd(ScaleGestureDetector detector) {
//        pdfView.loadPages();
//        hideHandle();
//        scaling = false;
//    }
//
//    @Override
//    public boolean onTouch(View v, MotionEvent event) {
//        if (!enabled) {
//            return false;
//        }
//        Log.e("DragPinchManager", "onTouch STEP 1");
//        boolean retVal = scaleGestureDetector.onTouchEvent(event);
//        retVal = gestureDetector.onTouchEvent(event) || retVal;
//
//        if (event.getAction() == MotionEvent.ACTION_UP) {
//            Log.e("DragPinchManager", "onTouch STEP 2");
//            if (scrolling) {
//                Log.e("DragPinchManager", "onTouch STEP 3");
//                scrolling = false;
//                onScrollEnd(event);
//            }
//            if(!pdfView.isZooming()) {
//                Log.e("DefaultScrollHandle", "onTouchEvent ACTION_UP");
//                x2 = event.getX();
//                float deltaX = x2 - x1;
//
//                if (Math.abs(deltaX) > MIN_DISTANCE) {
//                    // Left to Right swipe action
//                    if (x2 > x1) {
//                        //Toast.makeText(pdfView.getContext(), "Left to Right swipe [Next]", Toast.LENGTH_SHORT).show();
//                        pdfView.movePreviousPage();
//                    }
//                    // Right to left swipe action
//                    else {
//                        //Toast.makeText(pdfView.getContext(), "Right to Left swipe [Previous]", Toast.LENGTH_SHORT).show();
//                        pdfView.moveNextPage();
//                    }
//                } else {
//                    // consider as something else - a screen tap for example
//                    Log.e("DragPinchManager", "onTouch STEP 4");
//                    pdfView.onTapPage();
//                }
//            }else{
//                Log.e("DragPinchManager", "onTouch STEP 5");
//                pdfView.onTapPage();
//            }
//            return true;
//        } else if (event.getAction() == MotionEvent.ACTION_DOWN) {
//            Log.e("DefaultScrollHandle", "onTouchEvent ACTION_DOWN");
//            x1 = event.getX();
//            return true;
//        }
//        //Log.e("DragPinchManager", "onTouch STEP 4");
//        return retVal;
//    }
//
//    private void hideHandle() {
//        ScrollHandle scrollHandle = pdfView.getScrollHandle();
//        if (scrollHandle != null && scrollHandle.shown()) {
//            scrollHandle.hideDelayed();
//        }
//    }
//
//    private boolean checkDoPageFling(float velocityX, float velocityY) {
//        float absX = Math.abs(velocityX);
//        float absY = Math.abs(velocityY);
//        return pdfView.isSwipeVertical() ? absY > absX : absX > absY;
//    }
//}

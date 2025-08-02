var int;
var curr_seq;

function PlayAudio() {
    if (myArray.length > 0) {
        curr_Seq = 0;
        curr_Seq = getFstPlay();
        log("curr_Seq PAH: " + curr_Seq);
        if (curr_Seq >= 0) {
            clipStart = myArray[curr_Seq].start;
            clipEnd = myArray[curr_Seq].end;
            srcHighlight();
            window.interface.mediaPath(myArray[curr_Seq].src, myArray[curr_Seq].start, myArray[curr_Seq].end)
        } else if(myArray.length>0){//added to play file with no span id
        	curr_Seq = 0;
        	if(myArray[curr_Seq].srcId==="undefined"&&myArray[curr_Seq].src===getFileName())
        	 log("myArray[curr_Seq].src: " + myArray[curr_Seq].src);
        	window.interface.mediaPathNoId(myArray[curr_Seq].src, myArray[curr_Seq].start, myArray[curr_Seq].end)
        }
        else {
            window.interface.chapterCompleted()
        }
    } else {
        window.interface.chapterCompleted()
    }
    // $('.' + myArray[curr_Seq].fleId)[0].play();
    // int = setInterval(function(){clock()},50);
    // alert(JSON.stringify(myArray));
}

function getFstPlay() {
    var firstIndex = -1;
    for (var i = 0;
        (i <= myArray.length - 1) && (firstIndex == -1); ++i) {
    	log("myArray[i].srcId" + myArray[i].srcId);
    	if(myArray[i].srcId==="undefined")
    	{
    		
    	}else{
        var div = document.getElementById(myArray[i].srcId);
        if (div != null) {
            firstIndex = i;
        }
    	}
    }
    // alert(firstIndex);
    // if(firstIndex == -1)
    // return 0;
    // else
    return firstIndex;
}

function PauseAudio() {
    $('.' + myArray[curr_Seq].fleId)[0].pause();
    // clearInterval(int);
}


function continueAudio() {
    clipStart = myArray[curr_Seq].start;
    clipEnd = myArray[curr_Seq].end;

    srcHighlight();
    $('.' + myArray[curr_Seq].fleId)[0].play();
    // int = setInterval(function(){clock()},100);
}

function stopAudio() {
    $('.' + myArray[curr_Seq].fleId)[0].pause();
    $('.' + myArray[curr_Seq].fleId)[0].currentTime = 0;
    // clearInterval(int);
}

function removeHighlight(spanidx) {
    // alert(myArray[curr_Seq].srcId+"**"+curr_Seq);
	
//    var div = document.getElementById(myArray[curr_Seq].srcId);
//    div.style.backgroundColor = "transparent";
	
    // $('#' + myArray[curr_Seq].srcId).removeClass('correct');
 log("removeHighlight: " + spanidx + " " );

	/*if(myArray[curr_Seq].srcId==="undefined")
    	{
    		removeAllHighlight()
    	}else{
        */
//var div = document.getElementById(myArray[curr_Seq].srcId);
var div = document.getElementById(spanidx);
        if (div != null) {
        //   $("#" + myArray[curr_Seq].srcId).removeClass("-epub-media-overlay-active")
$("#" +spanidx ).removeClass("-epub-media-overlay-active")
}
/*else{
removeAllHighlight()
}*/
       // }
	
//    div.removeClass("-epub-media-overlay-active")
}

function removeAllHighlight() {
	$("body *").removeClass("-epub-media-overlay-active")
	
	
}

function srcHighlight(idx) {
    console.log("src " + idx);
    // $('#' + myArray[curr_Seq].srcId).addClass('correct');

//    var div = document.getElementById(myArray[curr_Seq].srcId);
//    div.style.backgroundColor = "#3399fe";
//    div.style.borderRadius = "5px";
    
//    div.className="-epub-media-overlay-active":
/*if(myArray[curr_Seq].srcId==="undefined")
    	{
    		removeAllHighlight()
    	}else{
        */
//var div = document.getElementById(myArray[curr_Seq].srcId);
var div = document.getElementById(idx);
        if (div != null) {
           $("#" + idx).addClass("-epub-media-overlay-active")
log("ENTERED JS");
window.interface.setHighLightDone();
        }
/*else{
removeAllHighlight()
}*/
//}
	
    
//    var rect = div.getBoundingClientRect();


    // $('.message').text("Coordinates: " + rect.left + "px, " + rect.top + "px"
    // + " " + div1.scrollLeft + " " + $(window).width());
    // window.interface.LogCord(rect.left,rect.top)
}



/*
 * function clock() { var curr_time = $('.' +
 * myArray[curr_Seq].fleId)[0].currentTime; // $('.message').text(curr_time
 * +'>='+ clipEnd);
 * 
 * if(curr_time < myArray[curr_Seq].start){ $('.' +
 * myArray[curr_Seq].fleId)[0].pause(); $('.' +
 * myArray[curr_Seq].fleId)[0].currentTime = myArray[curr_Seq].start; $('.' +
 * myArray[curr_Seq].fleId)[0].play(); }
 * 
 * if(curr_time >= clipEnd){ removeHighlight(); if(curr_Seq ==
 * (myArray.length-1)){ $('.' + myArray[curr_Seq].fleId)[0].pause(); $('.' +
 * myArray[curr_Seq].fleId)[0].currentTime = 0; } curr_Seq = curr_Seq + 1;
 * srcHighlight(); if(curr_Seq < myArray.length){ clipEnd =
 * myArray[curr_Seq].end; if(myArray[curr_Seq].play == 'F'){ $('.' +
 * myArray[curr_Seq-1].fleId)[0].pause(); $('.' +
 * myArray[curr_Seq].fleId)[0].currentTime = myArray[curr_Seq].start; $('.' +
 * myArray[curr_Seq].fleId)[0].play(); } } } }
 */
function hasNextToPlay() {
    if ((myArray.length) > curr_Seq) {
        if (document.getElementById(myArray[curr_Seq].srcId) != null)
        // if(myArray[curr_Seq].filepath===getFileName())
        {
            return true;
        } else {

            // alert(myArray[curr_Seq].filepath+"**"+getFileName());
             return false;
        }
    } else {
        return false;
    }
}

function highLightNext() {
log("highLightNext: " + curr_Seq + " " +myArray.length);
if(myArray.length>0)
{
    removeHighlight();
    curr_Seq = curr_Seq + 1;
    if (hasNextToPlay()) {
        srcHighlight();
        // window.interface.mediaStartEnd(myArray[curr_Seq].start,myArray[curr_Seq].end);

        window.interface.mediaPath(myArray[curr_Seq].src, myArray[curr_Seq].start, myArray[curr_Seq].end);
    } else {
        window.interface.chapterCompleted()
    }
}else{
 window.interface.chapterCompleted()
}
}

function highLightSameFileNext() {
    removeHighlight();
    curr_Seq = curr_Seq + 1;
    srcHighlight();
    window.interface.mediaStartEnd(myArray[curr_Seq].start, myArray[curr_Seq].end);
}

function getFileName() {
    var url = window.location.pathname;
    var lastUri = url.substring(url.lastIndexOf('/') + 1);
    if (lastUri.indexOf('?') != -1)
        return lastUri.substring(0, lastUri.indexOf('?'));
    else
        return lastUri;
}

function ReadSMIL(SmileFileName) {
    $.ajax({
        type: "POST",
        url: SmileFileName,
        dataType: "xml",
    })
        .done(function (xml) {
            // console.log(xml);

            var i = 0;
            $(xml).find('par').each(function () {
                myArray[i] = {};
                myArray[i].seq = i;
                // var cb = $(this).find('audio').attr('clipBegin').split(":");
                // var ce = $(this).find('audio').attr('clipEnd').split(":");
                // myArray[i].start = cb[cb.length-1];
                // myArray[i].end = ce[ce.length-1];

                myArray[i].start = getSeconds($(this).find('audio').attr('clipBegin'));
                myArray[i].end = getSeconds($(this).find('audio').attr('clipEnd'));

                myArray[i].src = $(this).find('audio').attr('src').replace("../", "");
                // myArray[i].srcId =
                // $(this).find('text').attr('src').split("#")[1];
                myArray[i].srcId = $(this).find('text').attr('src').replace("../", "").split("#")[1];
                myArray[i].filepath = $(this).find('text').attr('src').replace("../", "").split("#")[0];
                myArray[i].play = 'T';
                myArray[i].fleId = '';
                i = i + 1;
            });

            if (myArray.length > 0) {
                window.interface.setPlayVisible(true)
                CreateAudio();
//                document.addEventListener("click", fnGetID, true);
            } else {
                window.interface.setPlayVisible(false)
            }
        });
}

function CreateAudio() {
    var ReaderId = 0;

    for (var i = 0; i <= myArray.length - 1; ++i) {
        if ($("source[src='" + myArray[i].src + "']").length < 1) {
            ReaderId = ReaderId + 1;
            var audioElement = document.createElement('audio');
            audioElement.setAttribute('class', 'audioPlayer' + ReaderId);
            audioElement.setAttribute('id', 'audioPlayer' + ReaderId);

            var source = document.createElement('source');
            source.setAttribute('src', myArray[i].src);
            source.setAttribute('type', 'audio/mpeg');
            audioElement.appendChild(source);
            $('body').append(audioElement);
            myArray[i].fleId = 'audioPlayer' + ReaderId;
        } else {
            myArray[i].fleId = 'audioPlayer' + ReaderId;
        }
    }

    // alert(myArray[0].src);
}

function getSeconds(hms) {
    var seconds;
    var a = hms.split(':');
    if (hms.indexOf(':') >= 0) {

        seconds = (+a[0]) * 60 * 60 + (+a[1]) * 60 + (+a[2]);
    } else {
        var b = hms.replace("s", "");
        // alert(hms.replace("s",""));
        seconds = (b);
    }
    
    return seconds;

}

function isPlaying() {
    var player = document.getElementById(myArray[curr_Seq].fleId);
    if (player) {
        return $('#' + myArray[curr_Seq].fleId)[0].paused;
    } else {
        return false;
    }
    // && !player.ended && 0 < player.currentTime;
}

function TouchPlay(playId) {
    //removeHighlight();
    //window.interface.changePlayState(1)
    //curr_Seq = playId;

//    $('.' + myArray[curr_Seq].fleId)[0].pause();
    //clipStart = myArray[curr_Seq].start;
    //clipEnd = myArray[curr_Seq].end;
    //srcHighlight();
    // alert("hello "+myArray[curr_Seq].src);
    //window.interface.mediaPath(myArray[curr_Seq].src, myArray[curr_Seq].start, myArray[curr_Seq].end, "")
    // $('.' + myArray[curr_Seq].fleId)[0].currentTime =
    // myArray[curr_Seq].start;

window.interface.touchPlay(playId)
    // $('.' + myArray[curr_Seq].fleId)[0].play();
    // int = setInterval(function(){clock()},100);
}

function fnGetID(event) {

    curElement = event.target.id;
   // var ret = window.interface.isOverlayPlaying()
    
   // if (ret) {
     //   seq = -1;
      //  for (i = 0; i <= myArray.length - 1; ++i) {
      //      if (curElement == myArray[i].srcId) {
      //          seq = i;
     //       }
      //  }
//        alert('adf'+seq);
     //   if (seq > -1)
            TouchPlay(curElement);
    //}
    // else{
    // PlayAudio();
    // }
}

$(document).ready(function () {
   /* var CurCol = 0;
    // var SmilFname = getFileName().replace(/\.xhtml/i, ".smil");
    myArray = [];
    curr_Seq = 0;
    var SmilFname = window.interface.onready();
    
    log("SMILE PAH: " + SmilFname);
    if(SmilFname.length<=0)
    {
    	
    }else{
    ReadSMIL(SmilFname);*/
    /*
	 * var body_tag_css = { "background-color": "#ddd", "font-weight": "",
	 * "color": "#000" } $("body").css(body_tag_css);
	 */
     document.addEventListener("click", fnGetID, true);
   // }
    // $(".message").text("E" + $(window).width());

    // alert(($(window).width()/ 100));
    // var d = $('#mymarker').position();
    // alert(d.left);
    // alert($('.galley-rw').get(0).scrollWidth);

    // var div = document.getElementById("div1");
    // var rect = div.getBoundingClientRect();
    // alert(div.scrollHeight);
    // div.scrollLeft = div.scrollWidth + 100;
    // window.scrollTo(rect.left + 500,rect.top)
});

function log(msg) {
	if(true) {
		console.log(msg);
	}
}

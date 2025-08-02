var docTags;

function initDocTags() {
 
    docTags=document.getElementsByTagName('*');
}

function applyFontSizeToDocument(doc,fontSize) {
	alert('applyFontSizeToDocument '+fontSize);
    doc.body.style.webkitTextSizeAdjust= fontSize+'%';
    
    var frameTags=doc.getElementsByTagName('frame');
    var frameTagsLen=frameTags.length;
    for(var index=0;index<frameTagsLen;index++) {
        var frameTag=frameTags[index];
        var frameDoc=frameTag.contentWindow.document;
        applyFontSizeToDocument(frameDoc,fontSize);
    }
    
    var iframeTags=doc.getElementsByTagName('iframe');
    var iframeTagsLen=iframeTags.length;
    for(var index1=0;index1<iframeTagsLen;index1++) {
        var iframeTag=iframeTags[index1];
        var iframeDoc=iframeTag.contentWindow.document;
        applyFontSizeToDocument(iframeDoc,fontSize);
    }
}

function updateFontSize(fontSize) {
    applyFontSizeToDocument(document,fontSize);
}



function applyPreferenceToList(tagsList,prefName,prefValue) {
    var tagLength=tagsList.length;
    for(var index=0;index<tagLength;index++) {
        var docTag=tagsList[index];
        
        
        if(docTag.tagName.toLowerCase()=='frame' || docTag.tagName.toLowerCase()=='iframe') {
            var frameDoc=docTag.contentWindow.document;
            var frameDocTags=frameDoc.getElementsByTagName('*');
            applyPreferenceToList(frameDocTags,prefName,prefValue);
        }
        
        
        else if(docTag.tagName.toLowerCase()!='a')
            docTag.style.setProperty(prefName,prefValue);
    }
}

function applyPreferencesToList(tagsList,prefStr) {
    var prefData=JSON.parse(prefStr);
    var tagLength=tagsList.length;
    alert('applyPreferencesToList '+tagLength);
    for(var index=0;index<tagLength;index++) {
        var docTag=tagsList[index];
        if(docTag.tagName.toLowerCase()=='frame' || docTag.tagName.toLowerCase()=='iframe') {
            
            var frameDoc=docTag.contentWindow.document;
            var frameDocTags=frameDoc.getElementsByTagName('*');
            applyPreferencesToList(frameDocTags,prefStr);
        }
        
        else if(docTag.tagName.toLowerCase()!='a') {
            for(var prefName in prefData)
                docTag.style.setProperty(prefName,prefData[prefName]);
        }
    }
}

function updatePreference(prefName,prefValue) {
	 
    applyPreferenceToList(docTags,prefName,prefValue);
}


function updatePreferences(prefStr) {
    applyPreferencesToList(docTags,prefStr);
}


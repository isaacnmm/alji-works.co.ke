function filterHub(){
  var q=(document.getElementById("hub-q").value||"").toLowerCase();
  var items=document.querySelectorAll("#hub-list li"),shown=0;
  items.forEach(function(li){
    var ok=!q||li.textContent.toLowerCase().indexOf(q)!==-1;
    li.style.display=ok?"":"none";if(ok)shown++;
  });
  var cnt=document.getElementById("hub-cnt");if(cnt)cnt.textContent=shown+" guides";
}

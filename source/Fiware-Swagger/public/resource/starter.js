(function(){
    setTimeout(()=>{
        const u = document.querySelector(".topbar-wrapper svg");
        const a = document.createElement("img");//, {src:"/home.png", height:"40px"});
        a.setAttribute("src","/home.png");
        a.setAttribute("height","40px");
        u.parentNode.replaceChild(a, u);

        a.addEventListener("click",()=>{
            location.replace("/")
        })
    },100);
})();
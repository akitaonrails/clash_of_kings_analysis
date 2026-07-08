local KingdomTransWarPrepareView = class("KingdomTransWarPrepareView", function()
 return PopupBaseView:create() 
end)


local default_ccb_ui = "game.FestivalActivities.kingdomTrans.KingdomTransWarPrepareView_ui"

function KingdomTransWarPrepareView:ctor( ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	
	
    self.controller =  require("game.FestivalActivities.kingdomTrans.KingdomTransHerosViewController").getInstance()
 
	
end

function KingdomTransWarPrepareView:create( ccb_ui) 

	
	CCLoadSprite:call("loadDynamicResourceByName", "HeroMainTheme_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon_middle")
    CCLoadSprite:call("doResourceByCommonIndex", 208, true)
	local node = KingdomTransWarPrepareView.new(ccb_ui)
	if node:initNode() then return node end
end

function KingdomTransWarPrepareView:initNode( )	

    

    local isPad = CCCommonUtilsForLua:isIosAndroidPad() 
       self.scalePad = isPad == true and 2.4 or 1
   

   
     self.controller:reqWarPrepareTaskData() 
    self.controller:reqWarPrepareKingData()
      
	return true
end

function KingdomTransWarPrepareView:refreshKingData()
     self.ui.m_lbName:setString(self.controller.warPrepareKingData.kingName)
    self.ui.m_lbServer:setString(self.controller.warPrepareKingData.name)
    if self.controller.warPrepareKingData.kmsg ~= "" then
         self.ui.m_lbTalk:setString(self.controller.warPrepareKingData.kmsg)
    else
         self.ui.m_lbTalk:setString(getLang("146004"))
    end
   
 
    self.ui.m_nodeCountry:removeAllChildren()
     self.ui.m_sprKing:removeAllChildren()
    
    --  local picStr = self.controller.warPrepareKingData.pic.."_middle.png"
    local picStr = CCCommonUtilsForLua:call("getGeneralMiddleIcon", self.controller.warPrepareKingData.pic)

    -- dump(picStr,"KingdomTransWarPrepareView----")
     local picSF = CCLoadSprite:call("getSF",picStr)
     if picSF then
        local pic = CCLoadSprite:call("createSprite", picStr)
        pic:setScale(1.32)
         self.ui.m_sprKing:addChild(pic)
       
     end
     local banner = self.controller.warPrepareKingData.banner
     local kingflag =  banner == "" and "UN" or CCCommonUtilsForLua:changeFlagByRegCountryCOK(banner)
     kingflag = kingflag..".png"
     local flagSF = CCLoadSprite:call("getSF",kingflag)
     if flagSF then
        local flag = CCLoadSprite:call("createSprite", kingflag)
        flag:setScaleX(0.46)
        flag:setScaleY(0.39)
         self.ui.m_nodeCountry:addChild(flag)          

     end

     
 end 


function KingdomTransWarPrepareView:refreshUI()


	

     self.ui:setTableViewDataSource("m_tableViewTask",  self.controller.warPrepareTaskData.serverTaskArray)

end

function KingdomTransWarPrepareView:onEnter()
	self:setTitleName(getLang("170201")) 
   registerScriptObserver(self, self.refreshUI, "KingdomTransWarPrepareView_refresh")
     registerScriptObserver(self, self.refreshKingData, "KingdomTransWarPrepareView_refresh_kingdata")
   
end

function KingdomTransWarPrepareView:onExit()	
    unregisterScriptObserver(self, "KingdomTransWarPrepareView_refresh")
   
    unregisterScriptObserver(self, "KingdomTransWarPrepareView_refresh_kingdata")
end
function KingdomTransWarPrepareView:onClickDetailBtn( ... )
     local view = Drequire("game.CommonPopup.RankActComponent.RankActDesView").create(self.controller.actID)
     view:setTitle(getLang("182103"))
            PopupViewController:addPopupView(view)
    
end




return KingdomTransWarPrepareView

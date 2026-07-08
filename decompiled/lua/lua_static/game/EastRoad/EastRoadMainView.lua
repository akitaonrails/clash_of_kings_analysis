--东大路主界面
local EastRoadMainView = class("EastRoadMainView", PopupBaseView)

function EastRoadMainView:create()
    local view = EastRoadMainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "EastRoad_face")
    Drequire("game.TenKingdoms.TenKingdomsMainView_ui"):create(view, 0)
    if view:initView() then return view end
end

function EastRoadMainView:ctor()
    -- self.mainPage = 2
    self.curTag = 1
    self.uiLayers = {}
    self.uiPath = {
        "game.EastRoad.EastRoadMainNode",
        "game.EastRoad.EastRoadRankNode",
        "game.EastRoad.EastRoadRankNode"
    }
    self.ctrl = require("game.EastRoad.EastRoadCtl"):getInstance()
end

function EastRoadMainView:initView()
    self:setTitleName(getLang("52045259"))
    self.ui.m_tipBtn:setVisible(true)
    self.ui.m_tipBtn:setEnabled(true)
      --标题
    local dialog = {"52045262","52045263","52045264"}
    for i= 1,3 do
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_pageBtn"..i],getLang(dialog[i]))
    end
    self:refreshUI()
    return true
end

function EastRoadMainView:getRankData(tag)
    if tag <= 1 then
        return nil
    end
    local para5 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctrl.actId, "para5")
    if para5 == "" then
        para5 = "35366038,650271;35366039,650272"
    end
    local rankData = string.splitNSep(para5,";,")
    local isLocal = tag == 3
    local skinId = isLocal == true and "34051000" or "34051001"
    local id = isLocal == true and rankData[2][1] or rankData[1][1]
    local desc = isLocal == true and rankData[2][2] or rankData[1][2]
    local key = "TravelEast"
    local data = {skinId = skinId,id = id,key = key,desc = desc}
    return data
end

function EastRoadMainView:refreshUI()
    if self.curTag > 1 and self.uiLayers[self.curTag] then
        self.uiLayers[self.curTag]:removeFromParent()
        self.uiLayers[self.curTag] = nil
    end 
    if not self.uiLayers[self.curTag] then
       local size = self.ui.m_listNode:getContentSize()
       local data = self:getRankData(self.curTag)
       
       self.uiLayers[self.curTag] = Drequire( self.uiPath[self.curTag]):create(size,data)
       self.ui.m_listNode:addChild(self.uiLayers[self.curTag])
    end
   
    for i = 1, 3 do
       self.ui["m_pageBtn"..i]:setEnabled(self.curTag ~= i)
       if self.uiLayers[i] then
          self.uiLayers[i]:setVisible(self.curTag == i)
       end
    end
end
function EastRoadMainView:onClickPage(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 3 then
       return
    end
    if self.curTag ~= tag then
        self.curTag = tag
        self:refreshUI()
        
    end
end
function EastRoadMainView:onEnter()
    -- UIComponent:call("showPopupView", 1)
    -- self.ui.m_titleTxt:setString(getLang("52045259"))
    require("game.guide.LuaGuideController").getInstance():startEternalNightGuide3()
end

function EastRoadMainView:onClickTip(pSender, event)
    local view = Drequire("commonView.commonTipsView"):create({text = getLang("52045260")})
    PopupViewController:addPopupView(view)
end

return EastRoadMainView

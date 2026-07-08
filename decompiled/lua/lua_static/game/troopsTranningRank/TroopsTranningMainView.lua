--厉兵秣马活动 界面
local TroopsTranningMainView = class("TroopsTranningMainView", PopupBaseView)

function TroopsTranningMainView:create()
    local view = TroopsTranningMainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "57614_face")
    Drequire("game.TenKingdoms.TenKingdomsMainView_ui"):create(view, 0)
    if view:initView() then return view end
end

function TroopsTranningMainView:ctor()
    -- self.mainPage = 2
    self.curTag = 1
    self.uiLayers = {}
    self.uiPath = {
        "game.troopsTranningRank.TroopsTranningMainNode",
        "game.troopsTranningRank.TroopsTranningRankRealTimeView",
        "game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView"
    }
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57614", "para1")
    --para1 = "ReadyForBattleServerRank;35366035|ReadyForBattleUserRank;52049912;52049911"
    self.rankData = string.splitNSep(para1,"|;")
end

function TroopsTranningMainView:initView()
    
    self:refreshUI()
    return true
end

function TroopsTranningMainView:refreshUI()
    local size = self.ui.m_listNode:getContentSize()
    self.ui.m_listNode:removeAllChildren()
    local view
   if self.curTag == 1  then
      view = Drequire(self.uiPath[self.curTag]):create(size)
    
   else
        local data = self.rankData[self.curTag-1] or {}
        local params = {
            name =  data[1],
            id = data[2],
            viewSize = size,
            secondShowId = data[3]
        }
        view = Drequire(self.uiPath[self.curTag]):create(params)
    end

   self.ui.m_listNode:addChild(view)
      
  for i = 1, 3 do
      self.ui["m_pageBtn"..i]:setEnabled(self.curTag ~= i)
  end
end
function TroopsTranningMainView:onClickPage(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 3 then
       return
    end
    if self.curTag ~= tag then
        self.curTag = tag
        self:refreshUI()
        
    end
end
function TroopsTranningMainView:onEnter()
     self:setTitleName(getLang("52145708"))
end

return TroopsTranningMainView

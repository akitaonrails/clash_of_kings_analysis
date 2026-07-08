--黑骑士主界面
local HeiqishiMainView2 = class("HeiqishiMainView2", PopupBaseView)

function HeiqishiMainView2:create(viewSize)
    local view = HeiqishiMainView2.new()
    Drequire("game.activity.Heiqishi.HeiqishiMainView2_ui"):create(view, 1, viewSize)
    if view:initView() then return view end
end

function HeiqishiMainView2:ctor()
 
    self.curTag = 1
    self.uiLayers = {}
    self.uiPath = {
        "game.activity.Heiqishi.HeiqishiNode",
        "game.activity.Heiqishi.HeiqishiRankNode",
    }
end

function HeiqishiMainView2:initView()
    self:refreshUI()
    return true
end

function HeiqishiMainView2:refreshUI()
  if not self.uiLayers[self.curTag] then
    local size = self.ui.m_listNode:getContentSize()
      self.uiLayers[self.curTag] = Drequire( self.uiPath[self.curTag]):create(size)
      self.ui.m_listNode:addChild(self.uiLayers[self.curTag])
  end
  for i = 1, 2 do
    self.ui["m_pageBtn"..i]:setEnabled(self.curTag ~= i)
    if  self.uiLayers[i] then
        self.uiLayers[i]:setVisible(self.curTag == i)
    end
  end
end

function HeiqishiMainView2:onClickPage(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 2 then
       return
    end
    if self.curTag ~= tag then
        self.curTag = tag
        self:refreshUI()
    end
end

-- function HeiqishiMainView2:onClickTip()
--     FaqHelper:call("showSingleFAQ", "45332")
-- end

return HeiqishiMainView2

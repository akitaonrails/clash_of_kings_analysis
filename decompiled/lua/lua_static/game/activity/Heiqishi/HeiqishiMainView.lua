--黑骑士主界面
local HeiqishiMainView = class("HeiqishiMainView", PopupBaseView)

function HeiqishiMainView:create()
    local view = HeiqishiMainView.new()
    local ccbi = "HeiqishiMainView.ccbi"
   -- utils.getExtendClass( "Template_ui" ):create(view,ccbi,0,nil,true,{"onClickBtn","onClickBtnDismiss"})
    Drequire("game.activity.Heiqishi.HeiqishiMainView_ui"):create(view, 1)
    if view:initView() then return view end
end

function HeiqishiMainView:ctor()
 
    self.curTag = 1
    self.uiLayers = {}
    self.uiPath = {
        "game.activity.Heiqishi.HeiqishiNode",
        "game.activity.Heiqishi.HeiqishiRankNode",
    }
end

function HeiqishiMainView:initView()
    self:refreshUI()
    return true
end

function HeiqishiMainView:refreshUI()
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
function HeiqishiMainView:onClickPage(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 2 then
       return
    end
    if self.curTag ~= tag then
        self.curTag = tag
        self:refreshUI()
    end
end
function HeiqishiMainView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45332")
end
return HeiqishiMainView

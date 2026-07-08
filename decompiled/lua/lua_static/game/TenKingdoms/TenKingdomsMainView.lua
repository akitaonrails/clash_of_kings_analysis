--十大王国主界面
local TenKingdomsMainView = class("TenKingdomsMainView", PopupBaseView)

function TenKingdomsMainView:create()
    local view = TenKingdomsMainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "TenKingdoms_face")
    Drequire("game.TenKingdoms.TenKingdomsMainView_ui"):create(view, 1)
    if view:initView() then return view end
end

function TenKingdomsMainView:ctor()
    -- self.mainPage = 2
    self.curTag = 1
    self.uiLayers = {}
    self.uiPath = {
        "game.TenKingdoms.TenKingdomsMainNode",
        "game.TenKingdoms.TenKingdomsRankNode",
        "game.TenKingdoms.TenKingdomsLordRankNode"
    }
end

function TenKingdomsMainView:initView()
    
    self:refreshUI()
    return true
end

function TenKingdomsMainView:refreshUI()
  

  if not self.uiLayers[self.curTag] then
    local size = self.ui.m_listNode:getContentSize()
      self.uiLayers[self.curTag] = Drequire( self.uiPath[self.curTag]):create(size)
      self.ui.m_listNode:addChild(self.uiLayers[self.curTag])
  end
  if self.uiLayers[self.curTag].refreshUI then
     self.uiLayers[self.curTag].refreshUI()
  end
      
  for i = 1, 3 do
    self.ui["m_pageBtn"..i]:setEnabled(self.curTag ~= i)
    if  self.uiLayers[i] then
        self.uiLayers[i]:setVisible(self.curTag == i)
    end
  end
end
function TenKingdomsMainView:onClickPage(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 3 then
       return
    end
    if self.curTag ~= tag then
        self.curTag = tag
        self:refreshUI()
        
    end
end

return TenKingdomsMainView

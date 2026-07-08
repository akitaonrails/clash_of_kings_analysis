--合服活动2022 
local MergeServer2022View = class("MergeServer2022View", PopupBaseView)
function MergeServer2022View:create()
    local view = MergeServer2022View.new()
    Drequire("game.activity.MergeServer2022.MergeServer2022View_ui"):create(view, 0)
    if view:initView() then return view end
end
function MergeServer2022View:ctor()
    self.curTag = 1
    self.uiLayers = {}
    self.uiPath = {
        "game.activity.MergeServer2022.MergeServer2022TaskNode",
        "game.activity.MergeServer2022.MergeServer2022Shop",
        "game.activity.MergeServer2022.MergeServer2022RankNode"
    }
end
function MergeServer2022View:initView()
    self:refreshUI()
    return true
end
function MergeServer2022View:refreshUI()
    if not self.uiLayers[self.curTag] then
    local size = self.ui.m_listNode:getContentSize()
      self.uiLayers[self.curTag] = Drequire( self.uiPath[self.curTag]):create(size)
      self.ui.m_listNode:addChild(self.uiLayers[self.curTag])
    end
    for i = 1, 3 do
       self.ui["m_pageBtn"..i]:setEnabled(self.curTag ~= i)
       if self.uiLayers[i] then
          self.uiLayers[i]:setVisible(self.curTag == i)
       end
    end
end
function MergeServer2022View:onClickPage(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 3 then
       return
    end
    if self.curTag ~= tag then
       self.curTag = tag
       self:refreshUI()
    end
end
function MergeServer2022View:onEnter()
    self:setTitleName(getLang("360600"))
end
return MergeServer2022View

--[[ 
    手抓饭
    @author: Awen
    @date: 2022-03-07
 ]]
local FestivalActMakeDumplingsStoreView = class("FestivalActMakeDumplingsStoreView", function() return PopupBaseView:create() end)

function FestivalActMakeDumplingsStoreView.create(actId)
    local view = FestivalActMakeDumplingsStoreView.new()
    Drequire("game.activity.RamadanActivity.FestivalActMakeDumplingsStoreView_ui"):create(view, 0)
    view:initView(actId)
    return view
end

function FestivalActMakeDumplingsStoreView:initView(actId)
    self.actId = actId
    registerTouchHandler(self)
   -- self:call("setModelLayerOpacity", 0)
    local view = Drequire("game.activity.RamadanActivity.RamadanMakePilafStoreView"):create(self.actId)
    self.ui.m_nodeContent:addChild(view)
    self.MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
    local titleName = self.MakeController:getObjName()
    self.ui.m_labelTitle:setString(titleName)
end

function FestivalActMakeDumplingsStoreView:onClickBtnClose()
    self:closeSelf()
end


function FestivalActMakeDumplingsStoreView:onEnter()
  
     
   gNotifierCenter:listen("close_FestivalActMakeDumplingsStoreView", self.onClickBtnClose, self)
end
function FestivalActMakeDumplingsStoreView:onExit()
 
   gNotifierCenter:ignore("close_FestivalActMakeDumplingsStoreView", self.onClickBtnClose, self)
end

-------------------------------------------------------------- 
function FestivalActMakeDumplingsStoreView:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) == false then
        return true
    end
    return false
end

function FestivalActMakeDumplingsStoreView:onTouchMoved(x, y)
end

function FestivalActMakeDumplingsStoreView:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) == false then
        self:closeSelf()
    end
end

return FestivalActMakeDumplingsStoreView
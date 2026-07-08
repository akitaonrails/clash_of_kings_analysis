--积分途径解释界面
local ChristmasSockRecordView = class("ChristmasSockRecordView", function()
    return PopupBaseView:create()
end)

ChristmasSockRecordView.__index = ChristmasSockRecordView

function ChristmasSockRecordView.create(actId, title, filter)
	local view = ChristmasSockRecordView.new(actId)
	Drequire("game.activity.ChristmasSock.ChristmasSockRecordView_ui"):create(view, 0)
	if view:initView(actId, title, filter) == false then
		return nil
	end
  	return view
end

function ChristmasSockRecordView:initView(actId, title, filter)
    Dprint("ChristmasSockRecordView:initView")
    self.ctrl = require("game.activity.ChristmasSock.ChristmasSockController").getInstance()
    self.ui.m_labelTitle:setString(getLang("52665524"))
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)
    -- 数据
    dump(self.ctrl.m_records, "ChristmasSockRecordView:initView")
	self.ui:setTableViewDataSource("m_tableView",  self.ctrl.m_records)
    -- 打点
    LogController:postEventLog("BI_CHARISTMAS_SOCK_RECORD", {uid=PlayerInfoController:getUid(), time=getTimeStamp()})
	return true
end

-- 点击关闭
function ChristmasSockRecordView:onClickBtnClose(  )
	PopupViewController:call("removePopupView", self)
end

function ChristmasSockRecordView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function ChristmasSockRecordView:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
        self:onClickBtnClose()
	end
end

return ChristmasSockRecordView
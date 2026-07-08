local KingdomWarDonateInfoView = class("KingdomWarDonateInfoView", function()
    return PopupBaseView:create()
end)
KingdomWarDonateInfoView.__index = KingdomWarDonateInfoView

function KingdomWarDonateInfoView.create()
	local view = KingdomWarDonateInfoView.new()
	Drequire("game.activity.KingdomWar.KingdomWarDonateInfoView_ui"):create(view, 0)

	if view:initView() == false then
		return nil
	end
  	return view
end

function KingdomWarDonateInfoView:initView()
	Dprint("KingdomWarDonateInfoView:initView")
    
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
    local _xmlData = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", "57363", "para5")
    if _xmlData == nil then
        return false
    end
    local _data = {}
    local donate = string.split(_xmlData, "|")
    for k,v in pairs(donate) do
        table.insert(_data, v)
    end
	self.ui:setTableViewDataSource("m_tableView", _data)

	return true
end

-- 点击关闭
function KingdomWarDonateInfoView:onClickBtnClose(  )
	PopupViewController:call("removePopupView", self)
end

function KingdomWarDonateInfoView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function KingdomWarDonateInfoView:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
        self:onClickBtnClose()
	end
end

return KingdomWarDonateInfoView
--[[
    军团降临限时活动-信息对话框
	2019.1.11	Awen
]]

local TrainingTroopsInfoView = class("TrainingTroopsInfoView", function()
    return PopupBaseView:create()
end)
TrainingTroopsInfoView.__index = TrainingTroopsInfoView

function TrainingTroopsInfoView.create()
	local view = TrainingTroopsInfoView.new()
	Drequire("game.Training.troops.TrainingTroopsInfoView_ui"):create(view, 0)

	if view:initView() == false then
		return nil
	end
  	return view
end

function TrainingTroopsInfoView:initView()
	Dprint("TrainingTroopsInfoView:initView")
    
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
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("training_troops_fen")
    if _xmlData == nil then
        return false
    end
    local _data = {}
    for k,v in pairs(_xmlData) do
        table.insert( _data, {id=v.id, name=v.name, points=v.points} )
    end
    table.sort( _data, function(a, b)
        if a and b then
            local _aid = tonumber(a.id) or 0
            local _bid = tonumber(b.id) or 0
            return _aid < _bid
        end
        return false
    end)
    dump(_data, "TrainingTroopsInfoView:initView")
	self.ui:setTableViewDataSource("m_tableView", _data)

	return true
end

-- 点击关闭
function TrainingTroopsInfoView:onClickBtnClose(  )
	PopupViewController:call("removePopupView", self)
end

function TrainingTroopsInfoView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function TrainingTroopsInfoView:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
        self:onClickBtnClose()
	end
end

return TrainingTroopsInfoView
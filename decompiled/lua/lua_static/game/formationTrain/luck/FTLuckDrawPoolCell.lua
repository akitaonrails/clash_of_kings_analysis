-- @Author: yanwei
-- @Date:   2020-07-24 14:34:47
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-27 15:58:31
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTLuckDrawPoolCell = class('FTLuckDrawPoolCell', CCTableViewCell)

function FTLuckDrawPoolCell:create(  )
	local view = FTLuckDrawPoolCell.new()
	CCBLoadFile('FTLuckDrawPoolCell', view)
	view:initView()
	return view
end

function FTLuckDrawPoolCell:initView(  )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self:registerTouchFuncs()

    self.control = FormationTrainCtr:getInstance()
    self.configModel = self.control:getConfigModel()
    return true
end

function FTLuckDrawPoolCell:registerTouchFuncs()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:setSwallowsTouches(false)
end
--[[
endTime(long)    卡池结束时间（有这个字段就是限时卡池，没有就是常驻）
remain(int)    剩余抽卡次数 不传没有限制的抽
total(int)    总共抽卡次数
]]
function FTLuckDrawPoolCell:refreshCell( info, idx )
	-- 刷新cell
	self.info = info
	self.idx = idx
	self:updateSelect()
	self:unScheduleCutDown()
	local endTime = info.endTime
	self.m_lblEndTime:setVisible(false)
	if endTime then
		self.m_lblEndTime:setVisible(true)
		self:updateCutDown()
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCutDown(dt) end, 1, false)
	end
	local drawConfig = self.configModel:getFormationTrainActivityByDrawID(info.drawId)
	if drawConfig then
		local dialog = drawConfig.dialog
		local pic = self.configModel:getPoolPicByDrawId(tonumber(info.drawId))
		self.m_lblName:setString(getLang(dialog or ''))

		self.m_sprBg:setSpriteFrame(CCLoadSprite:call("loadResource", pic))
	end
	if info.remain then
		self.m_lblLeftTimes:setString(getLang('146333')..info.remain..'/'..info.total)--146333=剩余次数：
	end
end

function FTLuckDrawPoolCell:updateCutDown(  )
	local endTime = tonumber(self.info.endTime)/1000
	local nowTime = getTimeStamp()
	if nowTime >= endTime then
		--结束
		self:unScheduleCutDown()
		local cmd = self.control:getCmdManager()
		cmd:reqFormationTrainPool()
	else
		local leftTime = endTime - nowTime
		local _stamp = format_time(leftTime)
		self.m_lblEndTime:setString(getLang('105805', _stamp))--105805={0}后结束
	end
end

function FTLuckDrawPoolCell:unScheduleCutDown(  )
	if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function FTLuckDrawPoolCell:onTouchCell(  )
	self.control.clickPoolIdx = self.idx+1
	gNotifierCenter:trigger(Events.FormationTrainPoolSelect)
end

function FTLuckDrawPoolCell:updateSelect(  )
	-- 刷新选择
	if self.control.clickPoolIdx == self.idx+1 then
		--选中
		self.m_select:setVisible(true)
	else
		self.m_select:setVisible(false)
	end
end

function FTLuckDrawPoolCell:onTouchBegan( x,y )
	if isTouchInside(self.m_touchLayer, x, y) then
		return true
	end
	return false
end

function FTLuckDrawPoolCell:onTouchMoved( x,y )
	-- body
end

function FTLuckDrawPoolCell:onTouchEnded( x,y )
	if isTouchInside(self.m_touchLayer, x, y) then
		self:onTouchCell()
	end
end

function FTLuckDrawPoolCell:onEnter(  )
	gNotifierCenter:listen(Events.FormationTrainPoolSelect, self.updateSelect, self)
end

function FTLuckDrawPoolCell:onExit(  )
	gNotifierCenter:ignore(Events.FormationTrainPoolSelect, self.updateSelect, self)
	self:unScheduleCutDown()
end

return FTLuckDrawPoolCell
-- @Author: yanwei
-- @Date: 2020-12-03 16:31:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-12-03 16:32:35
-- 抽卡底部cell
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTNewLuckDrawCell = class('FTNewLuckDrawCell', CCTableViewCell)

function FTNewLuckDrawCell:create(  )
	local view = FTNewLuckDrawCell.new()
	CCBLoadFile('FTNewLuckDrawCell', view)
	view:initView()
	return view
end

function FTNewLuckDrawCell:initView(  )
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

function FTNewLuckDrawCell:registerTouchFuncs()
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
function FTNewLuckDrawCell:refreshCell( info, idx )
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
		local drawId = tonumber(info.drawId)
		local pic = self.configModel:getPoolPicByDrawIdNew(drawId)
		self.m_lblName:setString(getLang(dialog or ''))

		self.m_sprBg:setSpriteFrame(CCLoadSprite:call("loadResource", pic))
		self.m_sprBg:setScaleX(1)
		if drawId>=1 and drawId<=4 then
			self.m_sprBg:setScaleX(-1)
		end
	end
	if info.remain then
		self.m_lblLeftTimes:setString(getLang('146333')..info.remain..'/'..info.total)--146333=剩余次数：
	end
end

function FTNewLuckDrawCell:updateCutDown(  )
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

function FTNewLuckDrawCell:unScheduleCutDown(  )
	if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function FTNewLuckDrawCell:onTouchCell(  )
	self.control.clickPoolIdx = self.idx+1
	gNotifierCenter:trigger(Events.FormationTrainPoolSelect)
end

function FTNewLuckDrawCell:updateSelect(  )
	-- 刷新选择
	if self.control.clickPoolIdx == self.idx+1 then
		--选中
		self.m_select:setVisible(true)
	else
		self.m_select:setVisible(false)
	end
end

function FTNewLuckDrawCell:onTouchBegan( x,y )
	if isTouchInside(self.m_touchLayer, x, y) then
		return true
	end
	return false
end

function FTNewLuckDrawCell:onTouchMoved( x,y )
	-- body
end

function FTNewLuckDrawCell:onTouchEnded( x,y )
	if isTouchInside(self.m_touchLayer, x, y) then
		self:onTouchCell()
	end
end

function FTNewLuckDrawCell:onEnter(  )
	gNotifierCenter:listen(Events.FormationTrainPoolSelect, self.updateSelect, self)
end

function FTNewLuckDrawCell:onExit(  )
	gNotifierCenter:ignore(Events.FormationTrainPoolSelect, self.updateSelect, self)
	self:unScheduleCutDown()
end

return FTNewLuckDrawCell
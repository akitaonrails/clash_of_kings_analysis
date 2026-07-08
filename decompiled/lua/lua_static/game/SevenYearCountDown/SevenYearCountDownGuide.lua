--周年倒计时 周年导航界面
local SevenYearCountDownGuide = class("SevenYearCountDownGuide", function( )
	  return PopupBaseView:create()
end)

function  SevenYearCountDownGuide:ctor()
    self.ctrl = require("game.SevenYearCountDown.SevenYearCountDownCtl").getInstance()
end

function SevenYearCountDownGuide:create()
	local view = SevenYearCountDownGuide.new()
	CCLoadSprite:call("loadDynamicResourceByName", "SevenYearCountDown_face")
	Drequire("game.SevenYearCountDown.SevenYearCountDownGuide_ui"):create(view, 0)

	if view:initNode() then return view end
end

function SevenYearCountDownGuide:initNode( )
	local posStr = "1,2|2,3|11,4|12,5|5,6|6,7;7,8;8,9|13,10"
    self.boatWay = string.splitNSep(posStr,"|;")
    self.curDay  = self.ctrl:getCurDay()
    self.speed = 100
	self.localStr = table.concat({"isBoatPlayed",self.curDay,PlayerInfoController:getUid()})
	self:refreshUI()
	--小船是否播动画 当天播过一次就不播了
    self:initBoatPos()
    if not self:isTodayPlayed() then
		self:playBoatAction()
	end
    return true
end
function SevenYearCountDownGuide:initBoatPos()
	local way =  self.boatWay[self.curDay][1]
    way = string.split(way,",") 
	local x1,y1 = self.ui["m_nodeRoat"..way[1]]:getPosition()
	local x2,y2 = self.ui["m_nodeRoat"..way[2]]:getPosition()
	local startPos = ccp( x1,y1)
	local endPos = ccp( x2,y2)
	local pos =  self:isTodayPlayed() == true and endPos or startPos
	local angel = 90-self:getAngleByPos(startPos,endPos)
	self.ui.m_sprBoat:setRotation(angel)
	self.ui.m_sprBoat:setPosition(pos)
	
end

function SevenYearCountDownGuide:refreshUI()
	for i=1,6 do
		local node = self.ui["m_node"..i]
		local v = self.ctrl.reward[i]
		self.ui["m_btn"..i]:setEnabled(false)
		if v then
			self.ui["m_sprBox"..i]:setVisible(v.isReward ~= true)
			self.ui["m_btn"..i]:setEnabled(v.isUnLock)
			self.ui["m_sprBoxOpen"..i]:setVisible(v.isReward == true)
			--粒子
			local parName = "particle"..i
			
			if self[parName] then
				self[parName]:setVisible(v.isUnLock and v.isReward ~= true)
			elseif v.isUnLock and v.isReward ~= true then
				self[parName] = self:createPar()
				node:addChild(self[parName])
			end
		end
		
	end

end
--今日是否播放过了
function SevenYearCountDownGuide:isTodayPlayed()

	return cc.UserDefault:getInstance():getBoolForKey(self.localStr , false)

end
function SevenYearCountDownGuide:getAngleByPos(p1,p2)
	local x = p2.x - p1.x
	local y = p2.y - p1.y
	local angle = math.atan2(y, x) * 180 / math.pi
	return  angle 
end
function SevenYearCountDownGuide:playBoatAction()
	local ways =  self.boatWay[self.curDay]
	if not ways then return end
    --执行动画
	
	local rotateTime = 0.3
	local actions = {}
    for i,v in ipairs(ways) do
        local way =  string.split(v,",") 
		local x1,y1 = self.ui["m_nodeRoat"..way[1]]:getPosition()
		local x2,y2 = self.ui["m_nodeRoat"..way[2]]:getPosition()
		local startPos = ccp( x1,y1)
		local endPos = ccp( x2,y2)
        local angel = self:getAngleByPos(startPos,endPos) 

		local moveTime =  cc.pGetDistance(startPos, endPos) / self.speed
		local move = cc.MoveTo:create(moveTime,endPos)
		local rotate = cc.RotateTo:create(rotateTime,angel)
		table.insert(actions,move)
		if i < #ways then
			table.insert(actions,rotate)
		end
    end
	local sequence = cc.Sequence:create(unpack(actions))
	self.ui.m_sprBoat:stopAllActions()
	self.ui.m_sprBoat:runAction(sequence) 

	cc.UserDefault:getInstance():setBoolForKey(self.localStr , true)
end
function SevenYearCountDownGuide:createPar()
	local node = cc.Node:create()
	local beginColor = cc.c4b(0, 0, 0, 0)
	local endColor = cc.c4b(0, 0, 0, 0)
	for i = 1, 3 do
		local path = string.format("Loading_%d", i)
		local particle = ParticleController:call("createParticle", path)
		if (i == 1) then
			beginColor = cc.c4b(255 / 255, 200 / 255, 100 / 255, 100 / 255)
		elseif (i == 2) then
			beginColor = cc.c4b(255 / 255, 200 / 255, 0 / 255, 100 / 255)
		else
			beginColor = cc.c4b(255 / 255, 255 / 255, 255 / 255, 100 / 255)
		end

		particle:setStartColor(beginColor)
		particle:setEndColor(endColor)
		particle:setContentSize(cc.size(1000, 1000))
		node:addChild(particle)
	end
	return node
end

function SevenYearCountDownGuide:onClickBtnBox(pSender, event)
	local tag = pSender:getTag()
	if tag < 1 or tag > 7 then return end
	local view = Drequire("game.SevenYearCountDown.SevenYearCountDownReward"):create(tag)
	PopupViewController:addPopupView(view)
end
function SevenYearCountDownGuide:onClickBtnEnter()
	local view = Drequire("game.SevenYearCountDown.SevenYearCountDownActPage"):create()
	PopupViewController:addPopupInView(view)
end
function  SevenYearCountDownGuide:updateTime(dt)
	local leftTime = self.ctrl.activityEnd - getTimeStamp()
    if leftTime > 0 then
        self.ui.m_lbCountDown:setString(getLang("690148",format_time(leftTime)))
    else
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
        self.ui.m_lbCountDown:setString("00:00")
    end
end

function SevenYearCountDownGuide:onEnter( )
	self:setTitleName(getLang("690145"))
	registerScriptObserver(self, self.refreshUI, "SevenYearCountDown_refresh")
	local function update(dt) self:updateTime(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
	self:updateTime(0)
end
function SevenYearCountDownGuide:onExit( )
	unregisterScriptObserver(self, "SevenYearCountDown_refresh")
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end
return SevenYearCountDownGuide
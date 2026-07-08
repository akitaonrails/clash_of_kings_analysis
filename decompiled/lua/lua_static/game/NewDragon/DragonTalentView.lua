--[[
	新龙天赋
]]

local DragonTalentView = class("DragonTalentView", function()
		return PopupBaseView:create()
	end)
DragonTalentView.__index = DragonTalentView

local DragonConfig = require('game.NewDragon.DragonConfig')
local DragonTalentCell = Drequire("game.NewDragon.DragonTalentCell2")

-- -----------------------------------------------------------------
function DragonTalentView:create( uuid, father )
	local ret = DragonTalentView.new(uuid, father)
	Drequire("game.NewDragon.DragonTalentView_ui"):create(ret, 1)
	if ret:initView( uuid, father ) then
		return ret
	end
	return nil
end

function DragonTalentView:initView( uuid, father )
	self._uuid = uuid
	self._curTalentID = ""
	local dragonInfo = DragonController:call("getDragonInfoByUuid", self._uuid)
	if nil == dragonInfo then
		Dprint("DragonTalentView:initView【error】can't get dragonInfo")
		return false
	end
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 105, true)
	CCLoadSprite:call("loadDynamicResourceByName", "science")

	self._dragonId = dragonInfo:call("getBaseId")
	self.ui.m_titleTxt:setString(getLang(dragonInfo:call("getName")))
	-- 增加滚动框
	local listnode = self.ui.m_listNode
	if nil  == listnode then
		Dprint("DragonTalentView:initView【error】self.ui.m_listNode == nil")
		return false
	end

	listnode:removeAllChildren()
	local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(listnode:getContentSize())
	scrollView:setPosition(CCPoint(0,0))
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(1)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	listnode:addChild(scrollView)
	self._scrollView = scrollView

	local spr = CCLoadSprite:call("createSprite", "kji_line.png")
	self._spriteBatch = cc.SpriteBatchNode:createWithTexture(spr:getTexture())
	self._scrollView:addChild(self._spriteBatch)

	self:checkResetButtonState()
	DragonActiveSkillManagerNew.getInstance():reqDataAI(self._uuid)

	self:refreshView()
	return true
end

function DragonTalentView:checkResetButtonState()
	if not CCCommonUtilsForLua:isFunOpenByKey("dragon_talent_reload_switch") then
		self.ui.m_resetButton:setVisible(false)
	else
		self.ui.m_btnResetText:setString(getLang("105447")) --重置点数
		local cost = DragonActiveSkillManagerNew.getInstance():getTalentResetCost(self._dragonId)
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local state = DragonActiveSkillManagerNew.getInstance():getResetButState(self._dragonId)
		if playerInfo:getProperty("gold") < cost or state then
			self.ui.m_skillResetBtn:setEnabled(false)
		else
			self.ui.m_skillResetBtn:setEnabled(true)
		end
		self.ui.m_btnReseValue:setString(cost)
	end
end

function DragonTalentView:getAngleByPos(p1X, p1Y, p2X, p2Y)
	local p = {}
	p.x = p2X - p1X
	p.y = p2Y - p1Y

	local r = math.atan2(p.y, p.x) * 180/ math.pi
	return r
end

function DragonTalentView:refreshView(  )
	local manager = DragonActiveSkillManagerNew.getInstance()
	local ids = manager:getTalentIds(self._dragonId)
	-- dump(ids, 'DragonTalentView:refreshView')
	if nil == ids then
		return nil
	end

	local viewSize = self._scrollView:getContentSize()

	local cellWidth = 80
	local cellHeight = 160
	local curY = 80
	local curX = 0
	local maxY = 0

	-- 1. 计算y轴方向的最大值
	for k,v in pairs(ids) do
		local talentPos = manager:getTalentPos(self._dragonId, v)
		local pos = string.split(talentPos, ";")
		local posY = tonumber(pos[1])

		if posY > maxY then
			maxY = posY
		end
	end

	-- 2. 设置最大的高度
	local maxHeight = cellHeight * maxY
	self._scrollView:setContentSize(viewSize.width, maxHeight)

	-- 3. 增加子界面
	local lineOffsetX = 0
	local lineOffsetY = 0

	for k,v in pairs(ids) do
		local talentPos= manager:getTalentPos(self._dragonId, v)
		local pos = string.split(talentPos, ";")
		local posX = tonumber(pos[2])
		local posY = tonumber(pos[1])
		local realPosX =  posX  * cellWidth
		local realPosY =  curY + (maxY - posY) * cellHeight

		local cellView = DragonTalentCell:create(self._uuid, self._dragonId, v, self.ui.m_listNode)
		self._scrollView:addChild(cellView)
		-- 偏移0.5个大小
		lineOffsetX = -cellView:getContentSize().width / 2
		lineOffsetY = -cellView:getContentSize().height / 2

		realPosX = realPosX + lineOffsetX
		realPosY = realPosY + lineOffsetY

		cellView:setPositionX(realPosX)
		cellView:setPositionY(realPosY)
	end

	-- 4 设置滚动位置
	local nodeSize = self.ui.m_listNode:getContentSize()
	self._scrollView:setContentOffset(cc.p(0, nodeSize.height - maxHeight))

	-- 5. 画线
	for k,v in pairs(ids) do
		local talentPos= manager:getTalentPos(self._dragonId, v)
		local pos = string.split(talentPos, ";")
		local posX = tonumber(pos[2])
		local posY = tonumber(pos[1])
		local startPosX =  posX  * cellWidth
		local startPosY =  curY + (maxY - posY) * cellHeight

		local talentConPos = manager:getTalentRelation(self._dragonId, v)
		local conPos = string.split(talentConPos, "|")

		for i=1,#conPos,1 do
			local strPos = string.split(conPos[i], ";")
			local iendPosX = tonumber(strPos[2])
			local  iendPosY = tonumber(strPos[1])

			local  endPosX =  iendPosX * cellWidth
			local  endPosY = curY + (maxY - iendPosY) * cellHeight

			local spr = CCLoadSprite:call("createSprite", "kji_line.png")
			self._spriteBatch:addChild(spr)
			spr:setAnchorPoint(cc.p(0.5, 0.0))
			spr:setPositionX(startPosX)
			spr:setPositionY(startPosY)
			local angle= -self:getAngleByPos(startPosX, startPosY, endPosX, endPosY) + 90
			local len = cc.pGetDistance(cc.p(startPosX, startPosY), cc.p(endPosX, endPosY))
			local scale = len / spr:getContentSize().height
			spr:setRotation(angle)
			spr:setScaleY(scale)
		end
	end

	self.ui.m_lvDesLabel:setString(getLang("4200006"))
	self.ui.m_titleLabel:setString(getLang("4200007"))
end

function DragonTalentView:selectFirst()
	local manager = DragonActiveSkillManagerNew.getInstance()
	local ids = manager:getTalentIds(self._dragonId)
	if nil == ids then
		return nil
	end

	local minX = 100000
	local minY = 100000
	local findID = "0"

	for k,v in pairs(ids) do
		local talentPos= manager:getTalentPos(self._dragonId, v)
		local pos = string.split(talentPos, ";")
		local posX = tonumber(pos[2])
		local posY = tonumber(pos[1])

		if posY == minY then
			if posX < minX then
				minX = posX
				findID = v
			end
		end

		if posY < minY then
			minX = posX
			minY = posY
			findID = v
		end
	end

	if findID ~= "0" then
		CCSafeNotificationCenter:call("postNotification", "dragonTalentIconCell_selected", CCString:create(findID))
	end
end

function DragonTalentView:onAddButtonClick()
	if self._curTalentID ~= "" then
		DragonActiveSkillManagerNew.getInstance():reqUpgrade(self._uuid, self._curTalentID, "1")
	end
end

function DragonTalentView:onOneButtonClick()
	if self._curTalentID ~= "" then
		DragonActiveSkillManagerNew.getInstance():reqUpgrade(self._uuid, self._curTalentID, "2")
	end
end

function DragonTalentView:onSkillReset()
	local function confirmFunc()
        local function callback(params)
			if nil~= params then
	   			CCSafeNotificationCenter:call("postNotification", "dragonTalentCell_reset")	        	
	        	self:refleshTalent(false)
	        	CCSafeNotificationCenter:call("postNotification", "dragonTalentCell_reflesh1")
	        	self.ui.m_skillResetBtn:setTouchEnabled(true)
	        	self:checkResetButtonState()
			end	        
        end
        DragonActiveSkillManagerNew.getInstance():resetTanlenCommand(self._uuid,callback)
    end
    YesNoDialog:show(getLang("4200111"), confirmFunc)
    self.ui.m_skillResetBtn:setTouchEnabled(false)
end

function DragonTalentView:onAddPointButtonClick()
	local view = Drequire("game.NewDragon.DragonTalentPopupView").create(self._uuid)
	PopupViewController:call("addPopupView", view)
end

function DragonTalentView:refleshTalent( isSelect )
	-- 【awen】战略隐藏
	-- Dprint('DragonTalentView:refleshTalent')
	-- if self._curTalentID ~= "" then
	-- 	local manager = DragonActiveSkillManagerNew.getInstance()
	-- 	local name = manager:getTalentName(self._dragonId, self._curTalentID)
	-- 	local curDesc = manager:getCurTalentDesc(self._dragonId, self._curTalentID)
	-- 	local nextDesc = manager:getNextTalentDesc(self._dragonId, self._curTalentID)
	-- 	local maxDesc = manager:getMaxTalentDesc(self._dragonId, self._curTalentID)

	-- 	self.ui.m_skillTitleLabel:setString(name)
		
	-- 	if isSelect then
	-- 		self.ui.m_skillDesLabel:setString(curDesc)
	-- 		self.ui.m_nextLabel:setString(nextDesc)
	-- 		self.ui.m_fullLabel:setString(maxDesc)
	-- 	else
	-- 		local labelTbl = {{label=self.ui.m_skillDesLabel, text=curDesc},{label=self.ui.m_nextLabel, text=nextDesc},{label=self.ui.m_fullLabel, text=maxDesc}}
	-- 		for i,v in ipairs(labelTbl) do
	-- 			if v.label:isVisible() then
	-- 				local act1 = cc.ScaleTo:create(0.1, 1, 0)
	-- 				local act2 = cc.ScaleTo:create(0.3, 1, 1)
	-- 				local function callback(  )
	-- 					v.label:setString(v.text)
	-- 				end
	-- 				local callfunc= cc.CallFunc:create(callback)
	-- 				local seq = cc.Sequence:create(act1,callfunc,act2)
	-- 				v.label:stopAllActions()
	-- 				v.label:runAction(seq)
	-- 			end
	-- 		end
	-- 	end

	-- 	local str0 = getLang("4200010")
	-- 	local str1 = getLang("4200011")

	-- 	self.ui.m_addButton:setEnabled(true)
	-- 	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_addButton, str0)

	-- 	self.ui.m_oneButton:setEnabled(true)
	-- 	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_oneButton, str1)

		self._curPoint = DragonActiveSkillManagerNew.getInstance():getTalentPoints(self._dragonId)
		if self._lvBMFont==nil then
			self._lvBMFont = cc.LabelBMFont:create(star, "pve_fnt_boss.fnt")
			self.ui.m_nodePoint:addChild(self._lvBMFont)
		end
		if self._lvBMFont then
			self._lvBMFont:setString(self._curPoint)
		end

		self:animPlus()
	-- 	local canUpdagrad, errorStr = manager:canUpgrad(self._dragonId, self._curTalentID)

	-- 	if  canUpdagrad == true then
	-- 		self.ui.m_noLabel:setVisible(false)
	-- 		self.ui.m_addButton:setEnabled(true)
	-- 		self.ui.m_oneButton:setEnabled(true)
	-- 	else
	-- 		self.ui.m_noLabel:setVisible(true)
	-- 		self.ui.m_noLabel:setString("")
	-- 		if errorStr == "NeedLock" then
	-- 			local desc = manager:getUnlockDesc(self._dragonId, self._curTalentID)
	-- 			self.ui.m_noLabel:setString(getLang("4200009", desc))
	-- 		end
	-- 		if errorStr == "PointNotEough" then
	-- 			self.ui.m_noLabel:setString(getLang("4200008"))
	-- 		end

	-- 		self.ui.m_addButton:setEnabled(false)
	-- 		self.ui.m_oneButton:setEnabled(false)
	-- 	end
	-- end
end

function DragonTalentView:selectTanlent(data)
	self._curTalentID = data:getCString()
	self:refleshTalent(true)

	local view = Drequire("game.NewDragon.DragonTalentSkillView").create(self._uuid, self._curTalentID)
	PopupViewController:call("addPopupView", view)
end

function DragonTalentView:updateUI( )
	self:refleshTalent(false)
	self:checkResetButtonState()
	CCSafeNotificationCenter:call("postNotification", "dragonTalentCell_reflesh1")
end

function DragonTalentView:exchgGradeCallback(  )
	for i=1,3 do
		local particle = callItSelfCallFunc(LuaController, "createParticleForLua", string.format('particle/Collection_expF_%d', i))
		if nil ~=  particle then
			if (i==1) then
				particle:setStartColor(cc.c4f(1.0, 0.77, 0, 1.0))
				particle:setEndColor(cc.c4f(0, 0, 0, 0))
				particle:setPositionType(1)
			elseif (i==2) then
				particle:setStartColor(cc.c4f(1.0, 0.55, 0, 1.0))
				particle:setEndColor(cc.c4f(1, 0.96, 0.5, 0))
				particle:setPositionType(0)
			else                        
				particle:setStartColor(cc.c4f(1.0, 0.9, 0, 1.0))
				particle:setEndColor(cc.c4f(0, 0, 0, 0))
				particle:setPositionType(1)
			end

			particle:setAutoRemoveOnFinish(true)
			self.ui.m_nodeParticle:addChild(particle)

			local srcNodeX = self.ui.m_nodeParticle:getPositionX()
			local srcNodeY = self.ui.m_nodeParticle:getPositionY()
			local desNodeX = self.ui.m_lvNumLabel:getPositionX()
			local desNodeY = self.ui.m_lvNumLabel:getPositionY()
			-- Dprint('DragonCave_New:upgradeGradeCallback srcNodePos',i, srcNodeX,srcNodeY, desNodeX, desNodeY)
			local move1 = cc.MoveTo:create(2, cc.p(desNodeX - srcNodeX, desNodeY - srcNodeY))
			local ease1 = cc.EaseExponentialOut:create(move1)
			local rmv = cc.RemoveSelf:create()

			particle:runAction(cc.Sequence:create(ease1, rmv))
		end
	end

	if self._scheduleId then
		self:getScheduler():unscheduleScriptEntry(self._scheduleId)
	end

	local desPoint = DragonActiveSkillManagerNew.getInstance():getTalentPoints(self._dragonId)
	local addPoint = math.floor((desPoint - self._curPoint) / 10)
	if addPoint < 1 then
		addPoint = 1
	end
	self._scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) 
		-- 加增量
		self._curPoint = self._curPoint + addPoint
		if self._curPoint>desPoint then
			self._curPoint = desPoint
		end
		-- 更新界面
		if self._lvBMFont then
			if self._lvBMFont:getScale()==1 then
				self._lvBMFont:setScale(1.2)
			else
				self._lvBMFont:setScale(1)
			end
			self._lvBMFont:setString(self._curPoint)
			-- 结束计时器
			if self._curPoint>=desPoint then
				self._lvBMFont:setScale(1)
				self:getScheduler():unscheduleScriptEntry(self._scheduleId)
			end 
		end 
	end, 0.01, false)
end

-- 【awen】加号动画
function DragonTalentView:animPlus(  )
	if self.ui.m_iconPlus then
		self.ui.m_iconPlus:stopAllActions()
		self.ui.m_iconPlus:setScale(0.6)
		-- 当前拥有的天赋点数
		local curPoint = DragonActiveSkillManagerNew.getInstance():getTalentExchgPoints(self._dragonId)
		-- 可获得的天赋点数上限
		local maxPoint = DragonActiveSkillManagerNew.getInstance():getTalentExchgPointsMax(self._dragonId)
		-- 当剩余可分配天赋点数为0且未达到兑换上限时
		if DragonActiveSkillManagerNew.getInstance():getTalentPoints(self._dragonId) <= 0 and maxPoint>1 and curPoint<maxPoint then
			local scale1 = cc.ScaleTo:create(0.5, 1)
			local scale2 = cc.ScaleTo:create(0.5, 0.6)
			local sequence = cc.Sequence:create(scale1, scale2)
			local forever = cc.RepeatForever:create(sequence)
			self.ui.m_iconPlus:runAction(forever)
		end
	end
end

function DragonTalentView:onEnter(  )
	local function onRefresh( ref )
		self:updateUI()
	end
	local handler = self:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "dragonTalentInfo")

	local function onSelectTanlent( ref )
		self:selectTanlent(ref)
	end
	local handler1 = self:registerHandler(onSelectTanlent)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "dragonTalentIconCell_selected")

	-- 【awen】战略隐藏
	-- if self._curTalentID == "" then
	-- 	self:selectFirst()
	-- end
	self:refleshTalent(false)

	-- 【awen】
	registerScriptObserver(self, self.animPlus, "DragonTalentView.animPlus")
	local dragonInfo = DragonController:call("getDragonInfoByUuid", self._uuid)
	if dragonInfo then
		if DragonConfig:isUpgradeOpen(dragonInfo:call("getBaseId"), dragonInfo:call("getLevel")) then
			local dragonStage = dragonInfo:call("getGrade")             --当前阶
			local dragonMaxGrade = dragonInfo:call("getMaxGrade")       --当前最大阶
		    local dragonExchgGrade = dragonInfo:call("getExchgGrade")   --当前已兑换的阶
		    -- 【awen】打开天赋点数兑换
		    if (dragonStage>=dragonMaxGrade) and (dragonExchgGrade < dragonMaxGrade) then
				registerScriptObserver(self, self.exchgGradeCallback, 'DragonTalentView.exchgGrade')
				local view = Drequire('game.NewDragon.DragonAdvancedStageExchangeView').create(self._uuid)
				PopupViewController:call("addPopupView", view)
			end
		end
	end
end

function DragonTalentView:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonTalentInfo")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonTalentIconCell_selected")
	unregisterScriptObserver(self, "DragonTalentView.animPlus")
	unregisterScriptObserver(self, "DragonTalentView.exchgGrade")
	if self._scheduleId then
		self:getScheduler():unscheduleScriptEntry(self._scheduleId)
	end
end

return DragonTalentView
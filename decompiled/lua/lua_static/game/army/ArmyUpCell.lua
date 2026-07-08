--[[
	士兵进阶单元格
	2018.5.28	Awen
]]

local ArmyUpCell = class("ArmyUpCell", 
    function ( )
        -- return cc.TableViewCell:create()
        return cc.Layer:create()
    end
)
ArmyUpCell.__index = ArmyUpCell

function ArmyUpCell.create(  )
    local view = ArmyUpCell.new()
    Drequire("game.army.ArmyUpCell_ui"):create(view, 1)
    view:initView()
    return view
end

function ArmyUpCell:initView(  )
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)

    self.t_nodeIcons = {self.ui.m_iconNode1, self.ui.m_iconNode2, self.ui.m_iconNode3, self.ui.m_iconNode4, self.ui.m_iconNode5, self.ui.m_iconNode6}
    self.t_lvLabel = {self.ui.m_lvLabel1, self.ui.m_lvLabel2, self.ui.m_lvLabel3, self.ui.m_lvLabel4, self.ui.m_lvLabel5, self.ui.m_lvLabel6}
    self.t_sprIcons = {self.ui.m_icon1, self.ui.m_icon2, self.ui.m_icon3, self.ui.m_icon4, self.ui.m_icon5, self.ui.m_icon6}
    self.t_iconRoots = {self.ui.m_iconRoot1, self.ui.m_iconRoot2, self.ui.m_iconRoot3, self.ui.m_iconRoot4, self.ui.m_iconRoot5, self.ui.m_iconRoot6}

    for _, icon in ipairs(self.t_iconRoots) do
        icon:setUseTouchScale(true)
    end

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_upButton, getLang("101550"))   --101550=进阶一次

    self.ui.m_proSprite:setScaleX(0)
    self.ui.m_nodeTip:setVisible(false)
    local descTipNode = CommonItemDescNode:call("create", "", "", false)
    self.ui.m_nodeTip:addChild(descTipNode)
    self.descTipNode = descTipNode

    self.ui.m_nodeParticle:removeAllChildren(true)
    for i=1,3 do
        local particle = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/gloryProgress")
        if particle then
            self.ui.m_nodeParticle:addChild(particle)
            particle:setPosition(CCPoint(0, 0))
            particle:setScale(1)
        end
    end
    self.ui.m_nodeParticle:setVisible(false)

    self.ui.m_nodeLight:setVisible(false)
    self.isQuickPassLock = false

    if CCCommonUtilsForLua:isFunOpenByKey("arm_high_stren_train") then
        self.ui.m_nodeNewUp:setVisible(true)
        self:updateRewardBox()
    end

    self:initCResponseHandler()
end

function ArmyUpCell:refreshCell( info, idx )
	dump(info, 'ArmyUpCell:refreshCell info')
    self.v_parent = info.parent

    self:refresh()
end

function ArmyUpCell:refresh()
    Dprint('ArmyUpCell:refresh')
	-- 图标
	local nameIcons = ArmyController:getIconName(self.v_parent.v_tabIndex, #self.t_nodeIcons)
	-- dump(nameIcons, 'ArmyUpCell:refresh.  1. '..self.v_parent.v_tabIndex)
	for i=1,#self.t_nodeIcons do
		self.t_nodeIcons[i]:removeAllChildren()
		local spr = CCLoadSprite:createSprite(nameIcons[i])
		if spr then
			spr:setScale(1.2)
			self.t_nodeIcons[i]:addChild(spr)
		end
	end

	local data = ArmyController:getDataBase(self.v_parent.v_tabIndex)
	for i=1,#self.t_lvLabel do
		local item = data[i-1]
		if item then
			self.t_lvLabel[i]:getParent():setVisible(true)
			if item.curLv==item.maxLv then
				self.t_lvLabel[i]:setString('MAX')
			else
				self.t_lvLabel[i]:setString('Lv.'..item.curLv)
			end
		else
			self.t_lvLabel[i]:getParent():setVisible(false)
		end
	end

	-- 人物图
	local picName = ArmyController:getPicName(self.v_parent.t_buildType[self.v_parent.v_tabIndex+1])
    self.picName = picName
	Dprint('ArmyUpCell:refresh picName',picName)
	self.ui.m_picNode:removeAllChildren()
	if picName then
		local spr = CCLoadSprite:createSprite(picName)
		if spr then
			self.ui.m_picNode:addChild(spr)
		end
	end
    local trueCritTimes = ArmyController:getTrueCritTime()
	local totalCurLv,nextLv = ArmyController:getTotalLv(self.v_parent.v_tabIndex)
    self.totalCurLv = totalCurLv
	local dialog,lv = ArmyController:getReward(self.v_parent.v_tabIndex, totalCurLv)
	if dialog then
		Dprint('ArmyUpCell:refresh dialog 1',dialog)
		local list = string.split(dialog, '|')
		if list then
			local text = ''
			for i=1,#list do
				local item = string.split(list[i], ';')
				if item and #item==2 then
					if string.len(text)==0 then
						text = text .. getLang(item[1], item[2])
					else
						text = text .. ',' .. getLang(item[1], item[2])
					end
				end
			end
			Dprint('ArmyUpCell:refresh dialog 2',text)
			self.ui.m_rewardLabel:setString(getLang('101548',totalCurLv,lv-totalCurLv,text, trueCritTimes))		--101548=当前进阶等级{0},还需要{1}级可以获得{2}
		end
    else
        self.ui.m_rewardLabel:setString("")
	end

	-- 总等级
	self.ui.m_titleLabel:setString(getLang('101554', totalCurLv))	--101554=进阶等级:Lv{}
	self.ui.m_curLevel:setString('Lv.'..totalCurLv)

	self.ui.m_nodeItem:removeAllChildren()
	if totalCurLv<nextLv then
		self.ui.m_nextLevel:setString('Lv.'..nextLv)
		self.ui.m_upButton:setEnabled(true)
		self.ui.m_addNode:setVisible(true)
        self.ui.m_itemTimesLabel:setVisible(true)

		local curExp,exp,cost,costExtra,upTimes = ArmyController:getExpCost(self.v_parent.v_tabIndex, totalCurLv)
        local critLeftTime = trueCritTimes
        if upTimes then
            critLeftTime = critLeftTime - upTimes
        end
        if critLeftTime < 0 then
            critLeftTime = 0
        end
        self.ui.m_itemTimesLabel:setString(getLang("101745", critLeftTime))
        
		if curExp and exp then
            local _crit,_critMult = ArmyController:getCritData(self.v_parent.v_tabIndex)

            if nil ~= self.lastcCurExpValue then
                local curExpValue = tonumber(curExp)
                local addValueLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
                addValueLabel:setColor(cc.c3b(255, 138, 16))
                addValueLabel:setAnchorPoint(cc.p(0.5, 0.5))
                addValueLabel:setPosition(cc.p(0,30))
                if curExpValue > self.lastcCurExpValue then
                    self.addExp = curExpValue - self.lastcCurExpValue
                else
                    self.addExp = 0
                end
                if self.addExp > 0 then
                    if _crit == '1' then
                        addValueLabel:setString(getLang('101698',self.addExp))
                    else
                        addValueLabel:setString(getLang('101697',self.addExp))
                    end
                    local dst = ccp(0, 60)
                    local moveBy = cc.MoveTo:create(0.3, dst)
                    local scale1 = cc.ScaleTo:create(0.3,1.3)
                    local scale2 = cc.ScaleTo:create(0.3,1)
                    local fadeIn = cc.FadeIn:create(0.1)
                    local fadeOut = cc.FadeOut:create(0.3)
                    local p_back=ccp(0,-30)
                    local moveBack = cc.MoveTo:create(0.1, p_back)
                    local function relsaseNode()
                        addValueLabel = nil
                    end
                    local func = cc.CallFunc:create(relsaseNode)
                    local sc = cc.Sequence:create(fadeIn,scale1,moveBy,scale2,fadeOut,moveBack,func)
                    addValueLabel:runAction(sc)
                    self.ui.m_addExpNode:addChild(addValueLabel)
                end
            end
			self._curExp = curExp
			self._totalExp = exp
			self.ui.m_proLabel:setString(self._curExp..'/'..self._totalExp)
            self.lastcCurExpValue = tonumber(self._curExp)
            self.ui.m_proLabel:stopAllActions()
            
            if _crit=='1' then
                ArmyController:resetCritData(self.v_parent.v_tabIndex)
                local scale1 = cc.ScaleTo:create(0.2, 1.3)
                local scale2 = cc.ScaleTo:create(0.2, 1)
                local seq = cc.Sequence:create(scale1, scale2, nil)
                self.ui.m_proLabel:runAction(seq)
            end

			local process = math.min(curExp / exp, 1)
			Dprint('ArmyUpCell:process refresh',process)
	        self:refeshProcess(process)
		end
		if cost then
			local list = string.split(cost, ';')
			if list and #list==2 then
				self.v_goodsId = list[1]
				local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.v_goodsId))
				self.v_curOwnGoods = toolInfo:call("getCNT")
				self.v_curNeedGoods = list[2] + (tonumber(costExtra) or 0)
				self.ui.m_itemNumLabel:setString(CC_ITOA_2K(self.v_curOwnGoods)..'/'..CC_CMDITOA(self.v_curNeedGoods))

				-- 道具icon
				local iconPic = CCCommonUtilsForLua:call("getIcon", tostring(self.v_goodsId))
				if iconPic then
					local spr = CCLoadSprite:call("createSprite", iconPic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
			        if spr then
			            CCCommonUtilsForLua:call('setSpriteMaxSize', spr, 40, false)
			            self.ui.m_nodeItem:addChild(spr)
			        end
				end
			end
		end
	else
		self.ui.m_nodeParticle:setVisible(false)
		self.ui.m_nextLevel:setString('')
		self.ui.m_proSprite:setScaleX(1)
		self.ui.m_proLabel:setString('')
		self.ui.m_itemNumLabel:setString('')
		self.ui.m_upButton:setEnabled(false)
		self.ui.m_addNode:setVisible(false)
        self.ui.m_itemTimesLabel:setVisible(false)
	end
end


-- 刷新进度
function ArmyUpCell:refeshProcess( process )
    self.ui.m_proSprite:stopAllActions()
    local scaleto = cc.ScaleTo:create(0.4, process, 1)
    local seq = cc.Sequence:create(scaleto, nil)
    self.ui.m_proSprite:runAction(seq)

    -- 粒子
    if process>0 then
        self.ui.m_nodeParticle:setVisible(true)
        self.ui.m_nodeClip:setContentSize(cc.size( process * 412, 60))
        local desPosition = cc.p(self.ui.m_proSprite:getPositionX() + process * 412, self.ui.m_nodeParticle:getPositionY())
        local moveTo = cc.MoveTo:create(0.4, desPosition)
        local seq2 = cc.Sequence:create(moveTo, nil)
        self.ui.m_nodeParticle:stopAllActions()
        self.ui.m_nodeParticle:runAction(seq2)
    else
        self.ui.m_nodeParticle:setPositionX(self.ui.m_proSprite:getPositionX())
        self.ui.m_nodeParticle:setVisible(false)
    end
end


-- 打开属性界面
function ArmyUpCell:onTipsButtonClick(  )
    Dprint('ArmyUpCell:onTipsButtonClick')
    
    local view = Drequire("game.army.ArmyUpDetailView").create(self.v_parent.v_tabIndex)
    PopupViewController:call("addPopupView", view)
end

-- 打开获取道具
function ArmyUpCell:onAddButtonClick(  )
    Dprint('ArmyUpCell:onAddButtonClick',self.v_goodsId)
    if self.v_goodsId then
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:call("addPopupView", ItemGetMethodView:create(self.v_goodsId))
    end
    -- Test code
    -- CCSafeNotificationCenter:call("postNotification", "ArmyUpCell.animArmyUp", CCInteger:create(3))
end

-- 进阶
function ArmyUpCell:onUpButtonClick(  )
    Dprint('ArmyUpCell:onUpButtonClick')
    local ownGoods = tonumber(self.v_curOwnGoods) or 0
    local needGoods = tonumber(self.v_curNeedGoods) or 0
    if ownGoods<needGoods then
        self:onAddButtonClick()
        return
    end

    -- self.ui.m_upButton:setEnabled(false)
    if self.isQuickPassLock then
        self:stopUpgradeActions()
    else
        ArmyController:reqArmyUp(self.v_parent.v_tabIndex)
        --标记今天已经进阶过
        require("game.tipsEvent.TipsEventManager"):signHaveDoneToday("TipsEvent_Army_Advance")
    end
end

-- 高级进阶
function ArmyUpCell:onSeniorUpButtonClick()
    local levelLimit = ArmyController:getSeniorStrenLevel()
    if self.totalCurLv >= levelLimit then
        local view = Drequire("game.army.ArmySeniorUpPopupView").create(self.v_parent.v_tabIndex)
        PopupViewController:call("addPopupView", view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52246665", levelLimit))
    end
end

-- 高级重训
function ArmyUpCell:onRefineButtonClick()
    local levelLimit = ArmyController:getSeniorRedefineLevel()
    if self.totalCurLv >= levelLimit then
        local view = Drequire("game.army.ArmySkillRefineView"):create(self.v_parent.v_tabIndex, self.picName)
        PopupViewController:call("addPopupInView", view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52246664", levelLimit))
    end
end

-- 宝箱领奖
function ArmyUpCell:onClickGetReward()
	if self.canGetReward then
        ArmyController:reqGetBoxReward()
    end
end

-- 升级动画
function ArmyUpCell:animArmyUp( data )

    self.v_desPos = tolua.cast(data,"CCInteger"):getValue()
    Dprint('ArmyUpCell:animArmyUp',self.v_desPos)
    if nil ~= self.lastcCurExpValue then
        local curExpValue = tonumber(self._totalExp)
        if curExpValue > self.lastcCurExpValue then
            self.addExp = curExpValue - self.lastcCurExpValue
        else
            self.addExp = 0
        end
        if self.addExp > 0 then

            local addValueLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
            addValueLabel:setColor(cc.c3b(255, 138, 16))
            addValueLabel:setAnchorPoint(cc.p(0.5, 0.5))
            addValueLabel:setPosition(cc.p(0,10))
            local _crit,_critMult = ArmyController:getCritData(self.v_parent.v_tabIndex)
            if _crit == '1' then
                addValueLabel:setString(getLang('101698',self.addExp))
            else
                addValueLabel:setString(getLang('101697',self.addExp))
            end
            local dst = ccp(0, 30)
            local moveBy = cc.MoveTo:create(0.3, dst)
            local scale1 = cc.ScaleTo:create(0.3,1.3)
            local scale2 = cc.ScaleTo:create(0.3,1)
            local fadeIn = cc.FadeIn:create(0.1)
            local fadeOut = cc.FadeOut:create(0.3)
            local p_back=ccp(0,-30)
            local moveBack = cc.MoveTo:create(0.1, p_back)
            local function relsaseNode()
                addValueLabel = nil
            end
            local func = cc.CallFunc:create(relsaseNode)
            local sc = cc.Sequence:create(fadeIn,scale1,moveBy,scale2,fadeOut,moveBack,func)
            addValueLabel:runAction(sc)
            self.ui.m_addExpNode:addChild(addValueLabel)
        end
    end
    self.ui.m_proLabel:setString(self._totalExp..'/'..self._totalExp)
    Dprint('ArmyUpCell:process animArmyUp',1)
    self:refeshProcess(1)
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
            self.ui.m_nodeUpParticle:addChild(particle)

            local move1 = cc.MoveTo:create(0.85, cc.p(self.ui.m_nodeUpDest:getPositionX(),self.ui.m_nodeUpDest:getPositionY()))
            local ease1 = cc.EaseExponentialOut:create(move1)
            local rmv = cc.RemoveSelf:create()
            if i==1 then
                particle:runAction(cc.Sequence:create(ease1, rmv))
            else
                local function callback() self:animArmyUpIcon() end
                local call = cc.CallFunc:create(callback)
                particle:runAction(cc.Sequence:create(ease1, call, rmv))
            end
        end
    end
end

-- 设置图标轮转动画
function ArmyUpCell:animArmyUpIcon(  )
    self.t_itemPos = {}
    local data = ArmyController:getDataBase(self.v_parent.v_tabIndex)
    for i=0,#data+1 do
        if data[i] then
            if data[i].on=='1' then
                local _node = self.t_nodeIcons[i+1]:getParent()
                if _node then
                    table.insert(self.t_itemPos, {x=_node:getPositionX(), y=_node:getPositionY()})
                end
            end
        end
    end

    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    dump(self.t_itemPos,'ArmyUpCell:animArmyUpIcon t_itemPos')
    self.ui.m_nodeLight:setVisible(#self.t_itemPos > 0)
    if #self.t_itemPos > 1 then
        if self.m_isFaset then
            local index = self.v_desPos + 1
            self.ui.m_nodeLight:setPosition(cc.p(self.t_itemPos[index].x, self.t_itemPos[index].y))
            self.m_cresponseNode:showLight({self.t_lvLabel[index]})
            self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:animArmyUpOpenResult() end, 0.5, false)
        else
            self.v_animIndex = 0
            self.v_animFrame = 0
            self.v_animTurnFrame = 0
            self.v_animTotal = (#self.t_itemPos)*5 + self.v_desPos
            self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:animArmyUpRefresh() end, 0.05, false)
        end
    else
        if #self.t_itemPos==1 then
            self.ui.m_nodeLight:setPosition(cc.p(self.t_itemPos[1].x, self.t_itemPos[1].y))
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:animArmyUpOpenResult() end, 0.5, false)
    end
end

-- 播放图标轮转动画
function ArmyUpCell:animArmyUpRefresh( )
    self.isQuickPassLock = true
    Dprint('ArmyUpCell:animArmyUpRefresh================')
    local _size = #self.t_itemPos

    -- 要变化的圈数
    local turn = self.v_animFrame / _size / 2
    self.v_animTurnFrame = self.v_animTurnFrame + 1
    -- Dprint('ArmyUpCell:animArmyUpRefresh ',self.v_animFrame,turn,self.v_animTurnFrame)
    if self.v_animTurnFrame>turn then
        self.v_animTurnFrame = 0
        local data = ArmyController:getDataBase(self.v_parent.v_tabIndex)
        for i=1,_size do
            local _index = math.fmod(math.min(self.v_animIndex,self.v_animTotal),_size) + 1
            local _dataIndex = _index - 1
            local _level = data[_dataIndex].oldLv or data[_dataIndex].curLv   --优先使用老等级与最大级比较
            -- Dprint('ArmyUpCell:animArmyUpRefresh================_index ', _index, _level, data[_dataIndex].oldLv, data[_dataIndex].curLv, data[_dataIndex].maxLv)
            if data[_dataIndex].on=='1' and _level<data[_dataIndex].maxLv then
                self.ui.m_nodeLight:setPosition(cc.p(self.t_itemPos[_index].x, self.t_itemPos[_index].y))
                break
            else
                self.v_animIndex = self.v_animIndex + 1
            end
        end

        -- Dprint('ArmyUpCell:animArmyUpRefresh.  afaf',_index,self.v_animIndex,self.v_animTotal, self.v_animIndex,_size)
        self.v_animIndex = self.v_animIndex + 1
        if self.v_animIndex>self.v_animTotal then
            if self.v_scheduleId then
                self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            end

            self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:animArmyUpOpenResult() end, 0.5, false)
        end
    end
    -- 当前帧，每个循环+1
    self.v_animFrame = self.v_animFrame + 1
end

-- 升级动画结束，打开结果界面
function ArmyUpCell:animArmyUpOpenResult(  )
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    self:refresh()
    if self.m_isFaset then
        self.m_isFaset = false
        if self.m_cresponseNode then
            self.m_cresponseNode:onResponse({}, true)
        end
        self:setHit(self.v_parent.v_tabIndex, self.v_desPos)
    else
        local view = Drequire("game.army.ArmyUpPopupView").create(self.v_parent.v_tabIndex, self.v_desPos)
        PopupViewController:call("addPopupView", view)
    end
    CCSafeNotificationCenter:call("postNotification", "ArmyUpView.setIsAnim", CCInteger:create(0))
end

function ArmyUpCell:stopUpgradeActions()
    self:animArmyUpOpenResult()
    self:hideLight()
    self.isQuickPassLock = false
    self:refresh()
end


function ArmyUpCell:hideLight(  )
    self.ui.m_nodeLight:setVisible(false)
    self.isQuickPassLock = false
end

function ArmyUpCell:removeAddEftChild()
    self.ui.m_addExpNode:removeAllChildren()
end

function ArmyUpCell:updateRewardBox()
    self.canGetReward = ArmyController:updateRewardBoxView(self.ui.m_nodeBoxAni, self.ui.m_lblRwPro1, self.ui.m_lblRwPro2, self.ui.m_lblRwPro3)
end

function ArmyUpCell:onEnter(  )
    Dprint('ArmyUpCell:onEnter')
    registerScriptObserver(self, self.removeAddEftChild,"ArmyUpCell.removeEft")
    registerScriptObserver(self, self.refresh, "ArmyUpCell.refresh")
    registerScriptObserver(self, self.animArmyUp, "ArmyUpCell.animArmyUp")
    registerScriptObserver(self, self.hideLight, "ArmyUpCell.hideLight")
    registerScriptObserver(self, self.refresh, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.updateRewardBox, "MsgArmyUpdateRewardBox")
    registerScriptObserver(self, self.levelUpCallback, "ArmyUpCell.levelUpCallback")
end

function ArmyUpCell:onExit(  )
    Dprint('ArmyUpCell:onExit')
    unregisterScriptObserver(self, "ArmyUpCell.removeEft")
    unregisterScriptObserver(self, "ArmyUpCell.refresh")
    unregisterScriptObserver(self, "ArmyUpCell.animArmyUp")
    unregisterScriptObserver(self, "ArmyUpCell.hideLight")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "MsgArmyUpdateRewardBox")
    unregisterScriptObserver(self, "ArmyUpCell.levelUpCallback")

    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function ArmyUpCell:onTouchBegan(x, y)
    Dprint('ArmyUpCell:onTouchBegan',x,y)
    local data = ArmyController:getDataBase(self.v_parent.v_tabIndex)
    for i=1,#self.t_sprIcons do
        if (isTouchInside(self.t_sprIcons[i], x, y)) then
            local item = data[i-1]
            if item and item.on=='1' then
                local curLv = item.curLv
                if item.curLv==0 then
                    curLv = 1
                end
                local effect = ArmyController:getEffect(item.skillId, curLv)
                if effect then
                    local list = string.split(effect.effect, ';')
                    if list and #list==2 then
                        local content = item.curLv==0 and getLang(list[1],0) or getLang(list[1],list[2])
                        local tipTitle = self.v_parent:getTabTitle(self.v_parent.v_tabIndex)
                        self.descTipNode:call("setItemNameAndContent", tipTitle, content)
                        self.ui.m_nodeTip:setVisible(true)
                    
                        self.t_iconRoots[i]:setTouchScaled(true)
                        return true
                    end
                end
            end
        end
    end

    if (isTouchInside(self.ui.m_sprRwBox, x, y)) then
        if self.canGetReward then
            ArmyController:reqGetBoxReward()
        else
            self.m_descNode = ArmyController:createRewardBoxDescNode(self.m_descNode, x, y)
        end
        return true
    end
    return false
end

function ArmyUpCell:onTouchEnded(x, y)
    Dprint('ArmyUpCell:onTouchEnded')
    for _, icon in ipairs(self.t_iconRoots) do
        icon:setTouchScaled(false)
    end
    self.ui.m_nodeTip:setVisible(false)
    if self.m_descNode then
        self.m_descNode:setVisible(false)
    end
end

function ArmyUpCell:onUpButtonClick2()
    if not self.ui.m_upButton:isEnabled() then
        self.ui.m_upButton:setEnabled(false)
        return
    end
    self.m_isFaset = true
    self:onUpButtonClick()
end

function ArmyUpCell:levelUpCallback()
    if self.m_cresponseNode then
		self.m_cresponseNode:onResponse({}, true)
	end
    self.m_isFaset = false
end

function ArmyUpCell:setHit(armyType,pos)
    local data = ArmyController:getDataBase(armyType)
    if data and data[pos] then
        local d = data[pos]
        local oldLv = tonumber(d.oldLv) or 0
		local curLv = tonumber(d.curLv) or 0
        local effect1 = ArmyController:getEffect(d.skillId, oldLv)
        local item1 = nil
        local item2 = nil
		if effect1 then
			item1 = string.split(effect1.effect, ';')
		end
		local effect2 = ArmyController:getEffect(d.skillId, curLv)
		if effect2 then
			item2 = string.split(effect2.effect, ';')
		end
        local str = getLang('101625') .. "\n"
        if item2 and #item2==2 then
            local lv = 0
            if oldLv ~= 0 and item1 and #item1==2 then
                lv = atoi(item1[2])
            end
            str = str .. getLang(item2[1], atoi(item2[2]) - lv)
            LuaController:flyHint("", "", str)
        end
    end
    self:hideLight()
end

function ArmyUpCell:initCResponseHandler()
    local params = {}
    params.key = "long_press_operation_4"
    params.clickBtn = self.ui.m_upButton
	params.moduleType = 17
    params.requestFun = function()
        self:onUpButtonClick2()
        return true
    end
    params.canRequest = function()
        local result = self.ui.m_upButton:isEnabled()
        if not result then
            self.m_isFaset = false
        end
        return result
    end
    self.m_cresponseNode = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(self, params)
    self.ui.m_nodeCresponseParent:addChild(self.m_cresponseNode)
end

return ArmyUpCell
--[[
	龙天赋弹出框
	2018-4-4	Awen
--]]

local DragonTalentPopupView = class("DragonTalentPopupView", function()
    return PopupBaseView:create()
end)
DragonTalentPopupView.__index = DragonTalentPopupView

local DragonActiveSkillManagerNew = require("game.NewDragon.DragonActiveSkillManagerNew")
------------------------------------------ DragonTalentPopupView Start --------------------------------------------
function DragonTalentPopupView.create( uuid )
	local view = DragonTalentPopupView.new()
	Drequire("game.NewDragon.DragonTalentPopupView_ui"):create(view, 0)
	if view:initView( uuid ) == false then
		return nil
	end
  	return view
end

function DragonTalentPopupView:initView( uuid )
	Dprint("DragonTalentPopupView: uuid="..uuid)
	self._uuid = uuid

	local dragonInfo = DragonController:call("getDragonInfoByUuid", self._uuid)
	if dragonInfo==nil then
		Dprint("DragonTalentPopupView【error】can't find: uuid="..uuid)
		return false
	end
    self._dragonId = dragonInfo:call("getBaseId")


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

    -- 标题
    self.ui.m_titleLabel:setString(getLang("4200001"))      -- 4200001=兑换天赋点
	self.ui.m_tipsLabel:setString(getLang("4200003"))		-- 4200003=提示：提升巨龙等级可以获取更多天赋点数上限
	self.ui.m_skillTitleLabel:setString(getLang("4200004"))	-- 4200004=提升经验

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("4200005"))	-- 4200005=确认提升
	
	-- 滑动条
	self.ui.m_upProgress:setVisible(false)
	self.ui.m_proYBg:setVisible(false)
	self.ui.m_proYCur:setVisible(false)
	self.ui.m_proYBtn:setVisible(false)
	self.ui.m_progressNodes:setVisible(false)

	local sliderBg = CCLoadSprite:call("createScale9Sprite", "PRO_diban01.png")
    sliderBg:setAnchorPoint(ccp(0.5, 0.5))
    sliderBg:setPosition(self.ui.m_proYBg:getPosition())
    sliderBg:setContentSize(self.ui.m_proYBg:getContentSize())

    local proSp = CCLoadSprite:call("createSprite", "PRO_huangse.png")
    proSp:setScaleY(4)
    local thuSp = CCLoadSprite:call("createSprite", "ICON_huakuai.png")
    
    self.m_slider = CCSliderBar:call("createSlider",sliderBg, proSp, thuSp);
    self.m_slider:call("setProgressScaleX",sliderBg:getContentSize().width/proSp:getContentSize().width);
    self.m_slider:setTag(1)
    self.m_slider:setValue(1)
    self.m_slider:setMinimumValue(1);
	local function valueChanged(pSender)
        Dprint("m_slider valueChanged1")
        self:sliderCallBack()
    end
    self.m_slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
    self.ui.m_sliderContainer:addChild(self.m_slider, 1)

    --
    self.m_resNode = {self.ui.m_resNode1, self.ui.m_resNode2, self.ui.m_resNode3}
    self.m_iconNode = {self.ui.m_iconNode1, self.ui.m_iconNode2, self.ui.m_iconNode3}
    self.m_nameLabel = {self.ui.m_nameLabel1, self.ui.m_nameLabel2, self.ui.m_nameLabel3}
    self.m_numLabel1 = {self.ui.m_numLabel11, self.ui.m_numLabel21, self.ui.m_numLabel31}
    self.m_numLabel2 = {self.ui.m_numLabel12, self.ui.m_numLabel22, self.ui.m_numLabel32}
    self.m_yesSprite = {self.ui.m_yesSprite1, self.ui.m_yesSprite2, self.ui.m_yesSprite3}
    self.m_noSprite = {self.ui.m_noSprite1, self.ui.m_noSprite2, self.ui.m_noSprite3}
    self.m_addResButton = {self.ui.m_addResButton1, self.ui.m_addResButton2, self.ui.m_addResButton3}

    -- 编辑框
    local editSize = self.ui.m_useEditNode:getContentSize()
    local editpic = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")
    editpic:setContentSize(editSize)
    editpic:setInsetBottom(10)
    editpic:setInsetTop(10)
    editpic:setInsetRight(10)
    editpic:setInsetLeft(10)

    self.m_useEditTxt = CCEditBox:create(editSize, editpic)
    self.m_useEditTxt:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_useEditTxt:setMaxLength(12)
    self.m_useEditTxt:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_useEditTxt:setPosition(ccp(50,15))

    self.ui.m_useEditNode:addChild(self.m_useEditTxt)
    local function editCB (strEventName,pSender)  
        if tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            local count = tonumber(self.m_useEditTxt:getText()) or 1
            if count>self.m_sliderMaxValue then
            	count = self.m_sliderMaxValue
            end
            self.m_slider:setValue(count)
            self:update()
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
        end
    end
    self.m_useEditTxt:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

    --
    self._curPoint = -1
    self:setData()
    self:update()

    return true
end

function DragonTalentPopupView:setData(  )
	Dprint('DragonTalentPopupView:setData')
	-- 当前拥有的天赋点数
	local curPoint = DragonActiveSkillManagerNew.getInstance():getTalentExchgPoints(self._dragonId)
	Dprint('DragonTalentPopupView:setData curPoint',curPoint)
	self.xmlItemData = nil
	local xmlData = CCCommonUtilsForLua:getGroupByKey("dragon_talent_exp")
	for k,v in pairs(xmlData) do
		if tostring(self._dragonId) == tostring(v.base_id) and curPoint==tonumber(v.point) then
			self.xmlItemData = v
		end
	end
	if self.xmlItemData then
		-- 当前的经验值【Fixme】
		local curExp = tonumber(DragonActiveSkillManagerNew.getInstance():getExp(self._dragonId)) or 0
		-- 升级所需经验值
		local needExp = tonumber(self.xmlItemData.exp) or 1
		self.ui.m_proLabel:setString(getLang("102173", curExp, needExp))			--102173={0}/{1}
		local process = curExp * 1.0 / needExp
		if process > 1 then
			process = 1
		end

		-- 加升级粒子效果
	    local oldProcess = self.ui.m_proSprite:getScaleX()
	    if process-oldProcess > 0 then
	        self.ui.m_proSprite:stopAllActions()
	        self.ui.m_parBarNode:stopAllActions()

	        local function callback() 
	            self.ui.m_parBarNode2:removeAllChildren()
	            self.ui.m_parBarNode2:setScaleX(0.9)
	            local par1 = ParticleController:call("createParticle", "long_shengjibaoji1")
	            par1:setPosition(ccp(-10, 0))
	            self.ui.m_parBarNode2:addChild(par1)
	            par1:setAutoRemoveOnFinish(true)

	            local par2 = ParticleController:call("createParticle", "long_shengjibaoji2")
	            par2:setPosition(ccp(10, 0))
	            self.ui.m_parBarNode2:addChild(par2)
	            par2:setAutoRemoveOnFinish(true)
	        end
	        local callfunc= cc.CallFunc:create(callback)

	        local scaleto = cc.ScaleTo:create(0.4, process, 1)
	        local seq = cc.Sequence:create(scaleto, callfunc, nil)
	        self.ui.m_proSprite:runAction(seq)

	        self.ui.m_parBarNode:removeAllChildren()
	        local par = ParticleController:call("createParticle", "DragonExpUp")
	        par:setAutoRemoveOnFinish(true)
	        self.ui.m_parBarNode:addChild(par)

	        local totalWidth = 360
	        local oldPox = self.ui.m_proSprite:getPositionX() + 15
	        local oldPoy = self.ui.m_proSprite:getPositionY()
	        self.ui.m_parBarNode:setPositionX(oldPox + totalWidth*oldProcess)
	        local newPox = oldPox + totalWidth*process
	        local moveTo = cc.MoveTo:create(0.4, ccp(newPox, oldPoy))
	        self.ui.m_parBarNode:runAction(moveTo)
	    else 
	        self.ui.m_proSprite:setScaleX(process)
	    end

		Dprint('DragonTalentPopupView:setData curExp|needExp',curExp, needExp)

		local minValue = -1		-- 持有的道具数量/单次所需道具数量
		local itemList = string.split(tostring(self.xmlItemData.items), '|')
		if itemList then
			local itemListCount = #itemList
			for i=1,3 do
				if itemListCount >= i then
					local itemIdCount = string.split(itemList[i], ';')
					if itemIdCount and #itemIdCount >= 2 then
					    local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemIdCount[1]))
						local ownCount = toolInfo:call("getCNT")
					    local value = ownCount / tonumber(itemIdCount[2])		-- 持有数量/单次所需道具数量
					    Dprint('DragonTalentPopupView:setData ownCount|itemCount',ownCount,itemIdCount[2],value,itemIdCount[1])
					    if minValue < 0 or value < minValue then
					    	minValue = value
					    end
					end
				end
			end
		end
		minValue = math.floor(minValue)
		-- 设置滑动条最大值
		local maxNeed = (needExp - curExp) / tonumber(self.xmlItemData.exp_add)
		Dprint('DragonTalentPopupView:setData maxNeed', maxNeed, self.xmlItemData.exp_add)
		if maxNeed > math.floor(maxNeed) then
			maxNeed = maxNeed + 1
		end
		if maxNeed < 1 then
			maxNeed = 1
		end
		self.m_sliderMaxValue = math.max(1, math.min(maxNeed, minValue))
		Dprint('DragonTalentPopupView:setData maxValue', maxNeed, minValue, self.m_sliderMaxValue)
		self.m_slider:setMaximumValue(self.m_sliderMaxValue);
		self.m_slider:setValue(self.m_sliderMaxValue)
		self.m_useEditTxt:setText(tostring(self.m_sliderMaxValue))
		self.m_maxNeed = maxNeed
	else
		Dprint("DragonTalentPopupView:setData【error】can't get xmlData",self._dragonId,curPoint)
	end
end

function DragonTalentPopupView:update(  )
	Dprint('DragonTalentPopupView:update')
	-- 当前拥有的天赋点数
	local curPoint = DragonActiveSkillManagerNew.getInstance():getTalentExchgPoints(self._dragonId)
	-- 可获得的天赋点数上限
	local maxPoint = DragonActiveSkillManagerNew.getInstance():getTalentExchgPointsMax(self._dragonId)
	Dprint('DragonTalentPopupView:update curPoint|maxPoint',curPoint,maxPoint,self._curPoint)
	if self._curPoint==-1 then
		self._curPoint = curPoint
		self.ui.m_desLabel:setString(getLang("4200002", curPoint, maxPoint))		--4200002=当前点数：{0}/{1}
	elseif self._curPoint ~= curPoint then
		local scale1 = cc.ScaleTo:create(0.4, 1.3)
		local scale2 = cc.ScaleTo:create(0.4, 1.0)
		local function callback(  )
			self._curPoint = curPoint
			self.ui.m_desLabel:setString(getLang("4200002", curPoint, maxPoint))		--4200002=当前点数：{0}/{1}	

			for i=1,8 do
				local par = ParticleController:call("createParticle", "CrownDown_"..i)
	            self.ui.m_nodeContent:addChild(par)
	            par:setAutoRemoveOnFinish(true)
			end
		end
		local callfunc= cc.CallFunc:create(callback)
		local seq = cc.Sequence:create(scale1, callfunc, scale2, nil)
		self.ui.m_desLabel:stopAllActions()
	    self.ui.m_desLabel:runAction(seq)
	end
	Dprint('DragonTalentPopupView:update curPoint|maxPoint',curPoint, maxPoint)
	if curPoint >= maxPoint then
		self.ui.m_tipsLabel:setVisible(true)
	else
		self.ui.m_tipsLabel:setVisible(false)
	end

	if self.xmlItemData and self.m_maxNeed then
		-- Dprint('DragonTalentPopupView:update xmlItems', self.xmlItemData.items)		-- 200002;2|200001;1
		self.m_itemsID = {}
		local itemList = string.split(tostring(self.xmlItemData.items), '|')
		if itemList then
			local itemListCount = #itemList
			local itemAllNone = 0
			local sliderValue = math.floor(self.m_slider:getValue())

			for i=1,3 do
				self.m_resNode[i]:setVisible(itemListCount >= i)
				if itemListCount >= i then
					local itemIdCount = string.split(itemList[i], ';')
					if itemIdCount and #itemIdCount >= 2 then
						table.insert( self.m_itemsID, itemIdCount[1])
						-- 图标
						local pic = CCCommonUtilsForLua:call("getIcon", tostring(itemIdCount[1]))
					    if pic then
					        local spr = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
					        if spr then
					        	CCCommonUtilsForLua:call('setSpriteMaxSize', spr, 40)
					            self.m_iconNode[i]:addChild(spr)
					        end
					    end
					    -- 名称
					    self.m_nameLabel[i]:setString(getLang(CCCommonUtilsForLua:getPropById(tostring(itemIdCount[1]), "name")))

					    -- 数量
					    local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemIdCount[1]))
						local ownCount = toolInfo:call("getCNT")
						local needCount = self.m_maxNeed 	--self.m_sliderMaxValue--itemIdCount[2]  --* sliderValue
					    self.m_numLabel1[i]:setString(getLang("102173", CC_ITOA_K(ownCount),needCount))
					    if tonumber(ownCount) >= needCount then 	--tonumber(itemIdCount[2]) then
						    self.m_yesSprite[i]:setVisible(true)			-- 对号
						    self.m_addResButton[i]:setVisible(false)		-- 加号						   
						else
							itemAllNone = itemAllNone + 1
						    self.m_yesSprite[i]:setVisible(false)			-- 对号
						    self.m_addResButton[i]:setVisible(true)			-- 加号
						end
					    -- 叉号
					    self.m_noSprite[i]:setVisible( false )
					end
				end
			end
			self.m_useEditTxt:setText(tostring(sliderValue))
			self.ui.m_okButton:setEnabled(curPoint<maxPoint and itemAllNone <= 0 )
		end
	end
end

function DragonTalentPopupView:sliderCallBack(  )
	Dprint('DragonTalentPopupView:sliderCallBack')
	self:update()
end

-- 关闭按钮
function DragonTalentPopupView:onCloseButtonClick(  )
	CCSafeNotificationCenter:call("postNotification", "DragonTalentView.animPlus")
	PopupViewController:call("removePopupView", self)
end

-- 加
function DragonTalentPopupView:onProAddButtonClick(  )
	Dprint('DragonTalentPopupView:onProAddButtonClick')
	if self.m_slider then
		local v = self.m_slider:getValue() + 1
		if v > self.m_sliderMaxValue then
			v = self.m_sliderMaxValue
		end
		self.m_slider:setValue(v)
		self:update()
	end
end

-- 减
function DragonTalentPopupView:onProSubButtonClick(  )
	Dprint('DragonTalentPopupView:onProSubButtonClick')
	if self.m_slider then
		local v = self.m_slider:getValue() - 1
		if v < 1 then
			v = 1
		end
		self.m_slider:setValue(v)
		self:update()
	end
end

-- 加资源1
function DragonTalentPopupView:onAddResButton1Click(  )
	if self.ui.m_addResButton1:isVisible() then
		if self.m_itemsID and #self.m_itemsID >= 1 then
			self:onGetRes(self.m_itemsID[1])
		else
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525406"))
		end
	end
end

-- 加资源2
function DragonTalentPopupView:onAddResButton2Click(  )
	if self.ui.m_addResButton2:isVisible() then
		if #self.m_itemsID >= 2 then
			self:onGetRes(self.m_itemsID[2])
		end
	end
end

-- 加资源3
function DragonTalentPopupView:onAddResButton3Click(  )
	if self.ui.m_addResButton3:isVisible() then
		if #self.m_itemsID >= 3 then
			self:onGetRes(self.m_itemsID[3])
		end
	end
end

function DragonTalentPopupView:onGetRes( itemid )
	Dprint("DragonTalentPopupView:onGetRes", itemid)
	if itemid then
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemid))
	end
end
-- 
function DragonTalentPopupView:onOkButtonClick(  )
	Dprint('DragonTalentPopupView:onOkButtonClick', self.m_slider:getValue())
	DragonActiveSkillManagerNew.getInstance():reqEatItem(self._uuid, self.m_slider:getValue())
end

function DragonTalentPopupView:onEnter(  )
	Dprint("DragonTalentPopupView:onEnter")

	local function onRefresh( ref )
		self:setData()
		self:update()
	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "dragon_talent_popup_update")
end

function DragonTalentPopupView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragon_talent_popup_update")
end

function DragonTalentPopupView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function DragonTalentPopupView:onTouchMoved(x, y)
end

function DragonTalentPopupView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		self:onCloseButtonClick()
	end
end

return DragonTalentPopupView
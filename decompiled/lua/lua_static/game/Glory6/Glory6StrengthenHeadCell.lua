--[[ 
	祷告礼堂-强化界面单元格
 ]]
local armySkillNum = 4
local Glory6Manager = require("game.Glory6.Glory6Manager")
local touchPoint = {}

local Glory6StrengthenHeadCell = class("Glory6StrengthenHeadCell", cc.TableViewCell)

function Glory6StrengthenHeadCell:create(armyIndex, info, touchArea, _type)
    local ret = Glory6StrengthenHeadCell.new()
    Drequire("game.Glory6.Glory6StrengthenHeadCell_ui"):create(ret)
    if ret:initView(armyIndex, info, touchArea, _type) == false then
    	return nil
    end
    return ret
end

function Glory6StrengthenHeadCell:getBackground(flagId)
	if flagId and (flagId > 0 or flagId <= #BACKGROUND_CONFIG) then
		local bg = BACKGROUND_CONFIG[flagId]
		local flag_exist = bg["flag_bg"] ~= nil and bg["flag_bg"] ~= "" and self:checkSpriteFileExit(bg["flag_bg"])
		local icon_1_exist = bg["icon_bg_1"] ~= nil and bg["icon_bg_1"] ~= "" and self:checkSpriteFileExit(bg["icon_bg_1"])
		local icon_2_exist = bg["icon_bg_2"] ~= nil and bg["icon_bg_2"] ~= "" and self:checkSpriteFileExit(bg["icon_bg_2"])
		if flag_exist and icon_1_exist and icon_2_exist then
			return bg
		else
			return BACKGROUND_CONFIG[0]
		end
	else
		return BACKGROUND_CONFIG[0]
	end
end

function Glory6StrengthenHeadCell:checkSpriteFileExit(filename)
	local frame = CCLoadSprite:call("getSF", filename)
	return frame ~= nil
end

function Glory6StrengthenHeadCell:initView(armyIndex, info, touchArea, _type)
	local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
        
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

	self.touchLayer:registerScriptTouchHandler(onTouch)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

    self:setDataNew(armyIndex, info, touchArea, _type)
	return true
end

function Glory6StrengthenHeadCell:setDataNew(armyIndex, info, touchArea, _type)
    self._type = _type
    self.islock = false
	local sprBg1 = CCLoadSprite:createSprite("glory6-kuang8.png")

	-- 2019-10-30 背景板换成配置
	local flagId = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", info.id, "flag_bg")
	flagId = tonumber(flagId)
	if flagId == nil or flagId == "" then
		flagId = 0
	end

	self.backgroud = self:getBackground(flagId)
    self.ui.node_cellBg:removeAllChildren()
	local sprBg2 = CCLoadSprite:createSprite(self.backgroud["flag_bg"])
	local sprBg3 = CCLoadSprite:createSprite(self.backgroud["flag_bg"])
	if sprBg1 and sprBg2 and sprBg3 then
		self.ui.node_cellBg:addChild(sprBg2)
		sprBg2:setAnchorPoint(cc.p(1,1))
		self.ui.node_cellBg:addChild(sprBg3)
		sprBg3:setAnchorPoint(cc.p(1,1))
		sprBg3:setScaleX(-1)
		self.ui.node_cellBg:addChild(sprBg1)
		sprBg1:setPositionY(0)
	end
	self.m_armyIndex = armyIndex
	self.m_armyId = info.id
	self.m_listTbl = string.split(info.new_skill,";")--hxq 四种技能id
	if #self.m_listTbl ~= armySkillNum then
		return false
	end

    self.ui.m_lvNode:removeAllChildren()
	local num = CCCommonUtilsForLua:call("getPropByIdGroup","arms",self.m_armyId, "level")
	if num then
		local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num))
    	self.ui.m_lvNode:addChild(pic1)
	end
    local function sortByLevel(a,b)
		if Glory6Manager.armyData[a] and Glory6Manager.armyData[b] then
			local a_level = Glory6Manager.armyData[a].level
			local b_level = Glory6Manager.armyData[b].level
			return tonumber(a_level) < tonumber(b_level)
		else
			return false
		end
	end
	table.sort( self.m_listTbl,sortByLevel)
	self.m_imPortantSkillLevel = {}
	self.m_touchArea = touchArea
	self:setData()

	if _type == 1 then
		self.isChange = false
		self.ui.btn_armyInfo:setVisible(true)
		self.ui.skChangeSpr:setVisible(false)
		self.ui.sk_changeBG:setVisible(false)
	else
		self.isChange = true
		self.ui.btn_armyInfo:setVisible(false)
		self.ui.skChangeSpr:setVisible(true)
		self.ui.sk_changeBG:setVisible(true)
	end
end

function Glory6StrengthenHeadCell:setData()
	local armyHeadPic = ArmyController:call("getArmyIconById", tostring(self.m_armyId))
    local spr = CCLoadSprite:createSprite(armyHeadPic)
	if spr then
        -- 2019-10-30 背景板换成配置
        self.ui.node_armyHead:removeAllChildren()
		local iconBgName1 = self.backgroud["icon_bg_1"]
		local iconBgName2 = self.backgroud["icon_bg_2"]
		if iconBgName1 ~= nil and iconBgName1 ~= "" and iconBgName2 ~= nil and iconBgName2 ~= "" then
			local iconBg1 = CCLoadSprite:createSprite(iconBgName1)
			local iconBg2 = CCLoadSprite:createSprite(iconBgName2)
			-- 2019-10-30 混色
			iconBg1:setOpacity(51)
			iconBg2:setAnchorPoint(0,0)
			iconBg2:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE))
			iconBg1:addChild(iconBg2)
			iconBg1:setScale(1.25)
			self.ui.node_armyHead:addChild(iconBg1)
		end
    	self.ui.node_armyHead:addChild(spr)
	    if Glory6Manager.checkIsUnLock(self.m_armyId) then
	    	CCCommonUtilsForLua:call("setSpriteGray", spr, true)
	    	self.islock = true
	    else
	    	CCCommonUtilsForLua:call("setSpriteGray", spr, false)
	    	self.islock = false
	    end
    end
    --技能选择
    if self.m_listTbl and #self.m_listTbl == armySkillNum then
    	self.m_imPortantSkillLevel = {}
    	local info = Glory6Manager.armyData[self.m_listTbl[armySkillNum]]
        if info ~= nil then
            self.ui.node_armySkill:removeAllChildren()
		    local imPortantSkillId = Glory6Manager.armyData[self.m_listTbl[armySkillNum]].nowSkillId--2950000;2950100;2950200;2950300
		    local skillHeadPic = CCCommonUtilsForLua:getPropById(tostring(imPortantSkillId), "icon")..".png"
		    local sprSkill = CCLoadSprite:createSprite(skillHeadPic)
		    if self.islock then
				CCCommonUtilsForLua:call("setSpriteGray", sprSkill, true)
			end
		    if sprSkill then
		    	self.ui.node_armySkill:addChild(sprSkill)
		    end
		    ---技能等级最大max
			self.maxSpr = CCLoadSprite:createSprite("TxtMax.png")
		    self.maxSpr:setPositionY(-self.maxSpr:getContentSize().height*0.5)
		    self.ui.node_armySkill:addChild(self.maxSpr)
		    self.maxSpr:setVisible(Glory6Manager.getStrenType(imPortantSkillId) == StrenType.TopMax)
		   
		    self.ui.txt_skillName:setString(getLang(CCCommonUtilsForLua:getPropById(tostring(imPortantSkillId),"name")))
			
			local sInfo = Glory6Manager.armyData[self.m_listTbl[armySkillNum]]
			local skillLv = sInfo.level
			if self._type == 1 then skillLv = skillLv + sInfo.effectLv end
			self.ui.txt_skillLevel:setString(tostring(skillLv))
	    	self.ui.txt_skillLevel:setVisible(Glory6Manager.getStrenType(imPortantSkillId) ~= StrenType.TopMax)
	    end
		for i=1,3 do
			local temp_node = self.ui.m_mutiSkillNode:getChildByTag(i)
			local info = Glory6Manager.armyData[self.m_listTbl[i]]
			if info ~= nil then
				local imPortantSkillId = Glory6Manager.armyData[self.m_listTbl[i]].nowSkillId--2950000;2950100;2950200;2950300
			    local skillHeadPic = CCCommonUtilsForLua:getPropById(tostring(imPortantSkillId), "icon")..".png"
			    local sprSkill = CCLoadSprite:createSprite(skillHeadPic)
			    if self.islock then
			    	CCCommonUtilsForLua:call("setSpriteGray", sprSkill, true)
			    end
			    if sprSkill ~= nil and temp_node ~= nil then
                    local node_name = temp_node:getChildByTag(1)
                    node_name:removeAllChildren()
			    	local lvLabel_name = temp_node:getChildByTag(2)
					node_name:addChild(sprSkill)
					
					local sInfo = Glory6Manager.armyData[self.m_listTbl[i]]
					local skillLv = sInfo.level
					if self._type == 1 then skillLv = skillLv + sInfo.effectLv end
			    	lvLabel_name:setString(tostring(skillLv))
			    	node_name:setScale(0.5)

			    	 ---技能等级最大max
					self["maxSpr"..i] = CCLoadSprite:createSprite("TxtMax.png")
				    self["maxSpr"..i]:setPositionY(-self["maxSpr"..i]:getContentSize().height)
				    node_name:addChild(self["maxSpr"..i])
				    local isMax = Glory6Manager.getStrenType(imPortantSkillId) == StrenType.TopMax
				    self["maxSpr"..i]:setVisible(isMax)
                    lvLabel_name:setVisible(not(isMax))
			    end
			end
		end
	end
end

function Glory6StrengthenHeadCell:onClickArmyInfo()
	if self.islock then
		-- CCCommonUtilsForLua:call("flyHint", "", "", getLang("2910514"))
		local lockView = Drequire("game.Glory6.Glory6StrengthenLockView"):create(self.m_armyId)
		PopupViewController:addPopupView(lockView)
		return
	end
	local view = Drequire("game.Glory6.Glory6StrengthenArmyView"):create(self.m_armyId,self.m_listTbl,self.isChange)
	PopupViewController:addPopupInView(view)
end


function Glory6StrengthenHeadCell:onTouchBegan(x, y)
    touchPoint.x=x
    touchPoint.y=y
	if touchInside(self.ui.m_touchNode, x, y) and touchInside(self.m_touchArea, x, y) then
		return true
	end
	return false
end

function Glory6StrengthenHeadCell:onTouchMoved(x, y)
end

function Glory6StrengthenHeadCell:onTouchEnded(x, y)
    if math.abs(touchPoint.x-x)>10 or math.abs(touchPoint.y-y)>10 then
        return
    end
	if touchInside(self.ui.m_touchNode, x, y) and touchInside(self.m_touchArea, x, y) then
		self:onClickArmyInfo()
	end
end

return Glory6StrengthenHeadCell

------------------------------------------ Glory6StrengthenHeadCell End --------------------------------------------

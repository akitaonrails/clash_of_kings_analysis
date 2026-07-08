--[[
	龙天赋升级技能界面
	2018.5.24	Awen
]]--


local DragonTalentSkillView = class("DragonTalentSkillView", function()
    return PopupBaseView:create()
end)
DragonTalentSkillView.__index = DragonTalentSkillView

local DragonActiveSkillManagerNew = require("game.NewDragon.DragonActiveSkillManagerNew")
------------------------------------------ DragonTalentSkillView Start --------------------------------------------
function DragonTalentSkillView.create( uuid,talentId )
	local view = DragonTalentSkillView.new()
	Drequire("game.NewDragon.DragonTalentSkillView_ui"):create(view, 0)
	if view:initView( uuid,talentId ) == false then
		return nil
	end
  	return view
end

function DragonTalentSkillView:initView( uuid,talentId )
	Dprint("DragonTalentSkillView: uuid="..uuid,talentId)
	self._uuid = uuid
	self._talentId = talentId

	local dragonInfo = DragonController:call("getDragonInfoByUuid", self._uuid)
	if dragonInfo==nil then
		Dprint("DragonTalentSkillView【error】can't find: uuid="..uuid)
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

    -- 
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_addOneBtn, getLang("4200010"))		-- 4200010=增加一点
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_maxBtn, getLang("4200011"))		-- 4200011=全部加满
    self:refresh()

    return true
end

function DragonTalentSkillView:refresh(  )
	local manager = DragonActiveSkillManagerNew.getInstance()
	local points = manager:getTalentPoints(self._dragonId, self._talentId)
	local name = manager:getTalentName(self._dragonId, self._talentId)
	local desc = manager:getCurTalentDesc(self._dragonId, self._talentId)
    local curLevel = manager:getTalentCurLevel(self._dragonId, self._talentId)
    local maxLevel = manager:getTalentMaxLevel(self._dragonId, self._talentId)


	-- 标题
	self.ui.m_titleText:setString(name)
	-- 描述
	self.ui.m_descriptionText:setString(desc)
	-- 图标
	local spriteName = manager:getPic(self._dragonId, self._talentId)
    local spr = CCLoadSprite:call("createSprite", spriteName)
    if spr then
    	self.ui.m_picContainer:addChild(spr)
    end
    
    local _unlock,_condition = manager:isUnlock(self._dragonId, self._talentId)

    Dprint('DragonTalentSkillView:refresh', points, name, desc, curLevel, maxLevel, _unlock)
    if _unlock then
	    -- 参数
		local curParam,curIsper = manager:getParam(self._dragonId, self._talentId)
	    if curIsper=='1' then
	    	self.ui.m_curProTxt:setString(curParam..'%')
	    else	
	    	self.ui.m_curProTxt:setString(curParam)
	    end

	    if tonumber(curLevel)<tonumber(maxLevel) then
		    -- 等级
		    self.ui.m_lvText:setString(curLevel)
		    local nextLevel = math.min(maxLevel, curLevel+1)
		    self.ui.m_nextLVText:setString(nextLevel)

		    
		    local nextParam,nextIsper = manager:getNextLevelParam(self._dragonId, self._talentId)
		    if nextIsper=='1' then
			    self.ui.m_addTxt:setString('+'..tostring(nextParam- curParam)..'%')
			else
			    self.ui.m_addTxt:setString('+'..tostring(nextParam- curParam))
			end

			-- self.ui.m_addOneBtn:setEnabled(points>0)
			self.ui.m_maxBtn:setEnabled(points>0)
			if points == 0 then
				CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_addOneBtn, getLang("4200001"))
			else
				CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_addOneBtn, getLang("4200010"))	
			end
		else
			self.ui.m_curRomanNode:setVisible(false)
			self.ui.m_nextRomanNode:setPositionX(0)
		    self.ui.m_nextLVText:setString(curLevel)
		    self.ui.m_addTxt:setVisible(false)

			self.ui.m_curProTxt:setAnchorPoint(cc.p(0.5,0.5))

			self.ui.m_addOneBtn:setVisible(false)
			self.ui.m_maxBtn:setVisible(false)

		end
	else
        self.ui.m_hintText:setString(getLang("4200067"))		--4200067=满足以下全部条件既可解锁
        self.ui.m_curRomanNode:setVisible(false)
        self.ui.m_nextRomanNode:setVisible(false)
		self.ui.m_addOneBtn:setVisible(false)
		self.ui.m_maxBtn:setVisible(false)
        self.ui.m_proNode:setVisible(false)
        self.ui.m_lineSprite:setPositionY(-30)

        local _ids = string.split(_condition, ";")
        if _ids then
        	self.ui.m_lockNode:removeAllChildren()
        	local picWidth = 150
            for i=1,#_ids do
                if _ids[i] then
	                -- 图标背景
					local iconBg = CCLoadSprite:createSprite("BG_jinengkuang_bai.png")
		            local iconRBg = CCLoadSprite:createSprite("K_touxiangkuang01.png")
		            iconBg:setPositionX((i - 1) * picWidth)
		            iconRBg:setPositionX((i - 1) * picWidth)
		            self.ui.m_lockNode:addChild(iconBg)
		            self.ui.m_lockNode:addChild(iconRBg)

		            -- 图标
	                local _iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_talent", _ids[i], "icon")..".png"
	                local iconSpr = CCLoadSprite:call("createSprite", _iconName)
				    if iconSpr then
			            iconSpr:setPositionX( (i - 1) * picWidth)
			            iconSpr:setScale(0.8)
			            self.ui.m_lockNode:addChild(iconSpr)
			            CCCommonUtilsForLua:setSpriteGray(iconSpr, true);
				    end
				    
		            -- 等级
		            local lableStr = "Lv."
		            lableStr = lableStr..CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_talent", _ids[i], "level")
		            local label = cc.LabelTTF:create(lableStr, "Arial", 18)
		            label:setPosition(CCPoint((i - 1) * picWidth,-70))  
		            self.ui.m_lockNode:addChild(label)
                end
            end
            self.ui.m_lockNode:setPositionX(self.ui.m_lockNode:getPositionX() - picWidth / 2 * (#_ids - 1))
        end
	end
end

-- 加一点
function DragonTalentSkillView:onAddOneClick(  )
	local manager = DragonActiveSkillManagerNew.getInstance()
	local points = manager:getTalentPoints(self._dragonId, self._talentId)
	if points > 0 then
		manager:reqUpgrade(self._uuid, self._talentId, "1")
	else
		local view = Drequire("game.NewDragon.DragonTalentPopupView").create(self._uuid)
		PopupViewController:call("addPopupView", view)
	end
end

-- 加满
function DragonTalentSkillView:onMaxClick(  )
	local manager = DragonActiveSkillManagerNew.getInstance()
	manager:reqUpgrade(self._uuid, self._talentId, "2")	
end

-- 详情
function DragonTalentSkillView:onDetailBtnClick(  )
	Dprint('DragonTalentSkillView:onDetailBtnClick',self._dragonId, self._talentId)
	local view = Drequire("game.NewDragon.DragonTalentSkillDetailView").create(self._dragonId, self._talentId)
	PopupViewController:call("addPopupView", view)
end

-- 关闭
function DragonTalentSkillView:onCloseButtonClick(  )
	CCSafeNotificationCenter:call("postNotification", "DragonTalentView.animPlus")
	PopupViewController:call("removePopupView", self)
end

function DragonTalentSkillView:onEnter(  )
	Dprint("DragonTalentSkillView:onEnter")

	registerScriptObserver(self, self.refresh, "DragonTalentSkillView.refresh")
end

function DragonTalentSkillView:onExit()
	unregisterScriptObserver(self, "DragonTalentSkillView.refresh")
end

function DragonTalentSkillView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function DragonTalentSkillView:onTouchMoved(x, y)
end

function DragonTalentSkillView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_clickArea, self.touchBeganX, self.touchBeganY)) then
		self:onCloseButtonClick()
	end
end

return DragonTalentSkillView

local SoldierTrainingSkillCell = class("SoldierTrainingSkillCell", function()
    return cc.Layer:create()
end)

function SoldierTrainingSkillCell:create(index, info)
	local view = SoldierTrainingSkillCell.new()
    Drequire("game.SoldierTraining.SoldierTrainingSkillCell_ui"):create(view)
    view:initView(info, index)
	return view
end

function SoldierTrainingSkillCell:ctor(info)
    
end

function SoldierTrainingSkillCell:initView(info, index)
    self.ui.m_btnMask:setSwallowsTouches(false)
    self.m_ctrl = require("game.SoldierTraining.SoldierTrainingController").getInstance() 
    local view = self.m_ctrl:getView()
    if view then
        view:addSkillCell(self)
    end
    self:refreshCell(info, index)
end

function SoldierTrainingSkillCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "SoldierTrainingView_refreshSelect")
    registerScriptObserver(self, self.onShowLevelUp, "SoldierTrainingSkillCell_onShowLevelUp")
end

function SoldierTrainingSkillCell:onExit()
    unregisterScriptObserver(self, "SoldierTrainingView_refreshSelect")
    unregisterScriptObserver(self, "SoldierTrainingSkillCell_onShowLevelUp")
end

function SoldierTrainingSkillCell:refreshCell(info, idx)
    self.m_info = info
    self.m_index = idx + 1
    local level1, level2 = self.m_ctrl:getSkillLevelSize(info.level)
    self.ui.m_lbLevel:setString("Lv." .. level1)
    self:setLevel(level2)
    local view = self.m_ctrl:getView()
    if view then
        self.ui.m_spSelect:setVisible(self.m_index == view.m_skillIndex)
    end
    local configData = self.m_ctrl:getArmySkillDataById(info.armyId)
    if not configData then   
        return
    end
    local iconFrame = CCLoadSprite:call("getSF", string.format("%s.png", configData.config["skill_pic"..(idx+2)] or ""))
    if iconFrame then
        self.ui.m_spIcon:setSpriteFrame(iconFrame)
    end
end

function SoldierTrainingSkillCell:onShowLevelUp(obj)
    local intObj = tolua.cast(obj, "CCInteger")
    local index = intObj:getValue()
    if index ~= self.m_index then
        return
    end
    local level1, level2 = self.m_ctrl:getSkillLevelSize(self.m_info.level)
    self:showLevelAnimation(level2)
    if level2 == 5 then
        CCSafeNotificationCenter:postNotification("SoldierTrainingView_showMaskButtom", CCBool:create(true))
    end
end

function SoldierTrainingSkillCell:setLevel(level)
    for i = 1, 5 do
        self.ui["m_spLevel" .. i]:setVisible(i <= level)
    end
end

function SoldierTrainingSkillCell:showLevelAnimation(index)
    if not self.m_spineLevel then
        self.m_spineLevel = {}
    end
    local spine = self.m_spineLevel[index]
    if not spine then
        spine = self.m_ctrl:createAnimation("sk_soldierTraining_block.atlas", "sk_soldierTraining_block.json")
        if not spine then
            return
        end
        self.ui["m_nodeLevel" .. index]:addChild(spine)
        self.m_spineLevel[index] = spine
        local function spineEventComplete(event)
            spine:setVisible(false)
        end
        spine:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
    end
    spine:setVisible(true)
    spine:setAnimation(0, "animation", false)
    self.ui["m_spLevel" .. index]:setVisible(true)
    if index == 5 then
        self:showBigLevelUpAnimation()
    end
end

function SoldierTrainingSkillCell:onClickSelect()
    local view = self.m_ctrl:getView()
    if not view then
        return
    end
    if self.m_index == view.m_skillIndex then
        return
    end
    view:setSkillIndex(self.m_index)
end

function SoldierTrainingSkillCell:refreshSelect()
    local view = self.m_ctrl:getView()
    if not view then
        return
    end
    self.ui.m_spSelect:setVisible(self.m_index == view.m_skillIndex)
end

function SoldierTrainingSkillCell:showUnlockAnimation()
    if not self.m_spineUnlock then
        local animationObj = self.m_ctrl:createAnimation("sk_soldierTraining_levelup.atlas", "sk_soldierTraining_levelup.json")
        if not animationObj then
            return
        end
        self.ui.m_nodeUnlockAniParent:addChild(animationObj)
        self.m_spineUnlock = animationObj
    end
    self.m_spineUnlock:setAnimation(0, "animation", false)
end

function SoldierTrainingSkillCell:showBigLevelUpAnimation()
    if not self.m_spineLevelUp then
        local animationObj = self.m_ctrl:createAnimation("sk_soldierTraining_levelup2.atlas", "sk_soldierTraining_levelup2.json")
        if not animationObj then
            return
        end
        self.ui.m_nodeUnlockAniParent:addChild(animationObj)
        self.m_spineLevelUp = animationObj
        local function spineEventComplete(event)
            self:refreshCell(self.m_info,self.m_index-1)
            CCSafeNotificationCenter:postNotification("SoldierTrainingView_showMaskButtom", CCBool:create(false))
        end
        animationObj:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
    end
    self.m_spineLevelUp:setAnimation(0, "animation", false)
end

return SoldierTrainingSkillCell
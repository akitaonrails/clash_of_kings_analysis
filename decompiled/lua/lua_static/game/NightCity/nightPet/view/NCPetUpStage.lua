-- @Author: yanwei
-- @Date: 2021-07-21 16:00:09
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-21 16:00:09
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local NCPetUpStage = class('NCPetUpStage', PopupBaseView)

function NCPetUpStage:create(petObj)
    local view = NCPetUpStage.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCPetUpStage.ccbi",0,nil,true,
        {"onClickClose", "onClickOK"})
    if view:initView(petObj) then
        return view
    end
end

function NCPetUpStage:initView(petObj)
    registerTouchHandler(self)
    self.control = NCPetController:getInstance()
    self.configModel = self.control:getConfigModel()
    self.petModel = self.control:getPetModel()
    self.m_petObj = petObj
    local baseConfig = petObj.baseConfig
    -- 52237015=突破成功
    self.ui.m_titleLabel:setString(getLang('52237015'))
    self.ui.m_lblPetName:setString(getLang(baseConfig.name))
    -- 52236996=成长阶段
    -- 52236997=等级上限
    self.ui.m_lblPetStageDesc:setString(getLang('52236996')..':')
    local stageName = NCPetBaseInfo:getPetStageName(petObj.stage)
    self.ui.m_lblPetStageNext:setString(stageName)
    stageName = NCPetBaseInfo:getPetStageName(tonumber(petObj.stage)-1)
    self.ui.m_lblPetStage:setString(stageName)

    self.ui.m_lblPetLvDesc:setString(getLang('52236997'))
    local stageConfig = self.configModel:getNightPetStageExpConfigByStage(petObj.stage)
    self.ui.m_lblPetLvNext:setString(stageConfig.unlock_level)
    stageConfig = self.configModel:getNightPetStageExpConfigByStage(tonumber(petObj.stage)-1)
    self.ui.m_lblPetLv:setString(stageConfig.unlock_level)

    --52237018=解锁技能
    self.ui.m_lblPetSkillDesc:setString(getLang('52237018'))
    local skillInfos = self.petModel:getPetStageSkill(petObj)
    self.ui.m_nodeSkill:setVisible(#skillInfos>0)
    self.ui.m_nodeSkillEmpty:setVisible(#skillInfos<=0)
    self.ui.m_lblSkillEmpty:setString(getLang('52237274'))-- 52237274 无技能解锁
    if #skillInfos>0 then
        local petSkillObj = skillInfos[1].petSkillObj
        NCPetBaseInfo:setPetSkillInfo({
            icon_skill = self.ui.m_skillIcon1,
            name = self.ui.m_skillName1,
        },petSkillObj)
    end
    -- 确定
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOK, getLang("9400630"))  
    return true
end

function NCPetUpStage:onTouchBegan(x, y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        return true
    end

    return false
end

function NCPetUpStage:onTouchMoved(x, y)

end

function NCPetUpStage:onTouchEnded(x, y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        self:call("closeSelf")
    end
end

function NCPetUpStage:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function NCPetUpStage:onClickOK()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function NCPetUpStage:showPowerAni(power)
    if PowerCtrl:isOpenNightPetPower() then
        PowerCtrl:getInstance():showPowerAni(self, power)
    end
end

return NCPetUpStage
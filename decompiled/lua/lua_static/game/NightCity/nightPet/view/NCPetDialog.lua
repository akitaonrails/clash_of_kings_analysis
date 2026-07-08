-- @Author: yanwei
-- @Date: 2021-08-02 16:31:59
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-08-02 16:31:59
-- 宠物通用弹窗
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local NCPetDialog = class('NCPetDialog', PopupBaseView)

function NCPetDialog:create(params)
    local view = NCPetDialog.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCPetDialog.ccbi",1,nil,true,
        {'onClickOK', 'onClickCancel', 'onClickClose'})
    if view:initView(params) then
        return view
    end
end

function NCPetDialog:initView(params)
    self:registerTouchFuncs()
    -- 通用配置
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    params = params or {}
    self.m_params = params
    self.m_okcallback = nil
    self.m_cancelcallback = nil
    local title = params.title or getLang('52226956')--52226956=提示
    self.ui.m_lblTitle:setString(title)
    local content = params.content or ''
    self.ui.m_lblContent:setString(content)
    local btns = params.btns or {}
    local btnsUI = {self.ui.m_btnOK, self.ui.m_btnCancel}
    local btnsDialog = {getLang('101274'), getLang('108532')}
    if #btns == 1 then
        self.ui.m_btnOK:setPositionX(0)
    end
    for i,v in pairs(btnsUI) do
        local data = btns[i]
        if data then
            v:setVisible(true)
            v.callback = data.callback
            local dialog = v.title or btnsDialog[i]
            CCCommonUtilsForLua:setButtonTitle(v, dialog)
        else
            v:setVisible(false)
        end
    end

    return true
end

function NCPetDialog:showPetDesc(baseConfig)
    -- 宠物故事
    self.ui.m_nodePetDesc:setVisible(true)
    NCPetBaseInfo:setPetBaseConfigInfo({
        iconPet = self.ui.m_sprIcon_pd,
        name = self.ui.m_lblName_pd,
        desc = self.ui.m_lblDesc_pd,
    }, baseConfig)
end

function NCPetDialog:showPetSkillDesc(petSkill)
    -- 宠物技能描述
    self.ui.m_nodeSkillDesc:setVisible(true)
    NCPetBaseInfo:setPetSkillInfo({
        level = self.ui.m_lblLv_sd,
        name = self.ui.m_lblName_sd,
        icon_skill = self.ui.m_sprIcon_sd,
        desc = {lbl = self.ui.m_lblDesc_sd, rich = true},
    }, petSkill)
    local cfg = self.petModel:getPetSkillConfig(petSkill)
    local groupConfig = cfg.groupConfig
    local isUse = groupConfig.skill_type == '2'
    self.ui.m_nodeTime:setVisible(isUse)
    if isUse then
        local cd = tonumber(cfg.baseConfig.cd) or 0
        self.ui.m_lblCD:setString('cd:'..self.control:formatLeftTime(cd))
    end
end

function NCPetDialog:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBG, x, y) then
        self.touchType = 1
    end
    return true
end

function NCPetDialog:onTouchMoved(x, y)

end

function NCPetDialog:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBG, x, y)==false then
        self:call('closeSelf')
    end
end

function NCPetDialog:onClickOK()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local callback = self.ui.m_btnOK.callback
    if callback then
        callback()
    end
    self:call('closeSelf')
end

function NCPetDialog:onClickCancel()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local callback = self.ui.m_btnCancel.callback
    if callback then
        callback()
    end
    self:call('closeSelf')
end

function NCPetDialog:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

return NCPetDialog
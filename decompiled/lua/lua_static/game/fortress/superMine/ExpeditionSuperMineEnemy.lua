local ExpeditionSuperMineEnemy = class("ExpeditionSuperMineEnemy", Drequire("game.fortress.superMine.ExpeditionSuperMineView"))

function ExpeditionSuperMineEnemy:create(cityIndex, tileData)
    local view = ExpeditionSuperMineEnemy.new(cityIndex, tileData)
    if view:initView() then return view end
end

function ExpeditionSuperMineEnemy:initView()
    self.ui.m_selfNode:setVisible(false)
    self.ui.m_allyNode:setVisible(false)
    self.ui.m_foeNode:setVisible(true)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_plunderBtn, getLang("600090"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_attackBtn, getLang("600087"))

    local plunderNum = atoi(self.tileData.pld)
    local plunderMax = atoi(self.tileData.pldm)
    local plunderRate = atoi(self.tileData.pldr) * 100
    self.ui.m_plunderTxt:setString(getLang("600088"))
    self.ui.m_plunderNum:setString(plunderNum .. "/" .. plunderMax)
    self.ui.m_plunderRate:setString(getLang("600089"))
    self.ui.m_plunderRateNum:setString(plunderRate .. "%")
    self.ui.m_pointReduceTxt:setString(getLang("600091"))

    --拉升背景向下
    self.ui.m_bg:setContentSize(cc.size(530, 548))

    if plunderNum >= plunderMax then self.ui.m_plunderBtn:setEnabled(false) end

    return true
end

function ExpeditionSuperMineEnemy:onClickPlunder()
    local function plunder()
        WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, -1, -1, "", 0, 1, 0, false, 0, 0, -1, true)
        self:call("closeSelf")
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(plunder))
    else
        plunder()
    end
end

function ExpeditionSuperMineEnemy:onClickAttack()
    local function attack()
        WorldController:call("openMarchDeploy", self.cityIndex, 1)
        self:call("closeSelf")
    end

    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(attack))
    else
        attack()
    end
end

return ExpeditionSuperMineEnemy
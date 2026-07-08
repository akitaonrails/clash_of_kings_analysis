-- @Author: yanwei
-- @Date: 2021-07-21 11:01:37
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-21 11:01:37
-- 宠物升级界面
local NCPetGuideCtl = require('game.NightCity.nightPet.NCPetGuide.NCPetGuideCtl').getInstance()
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local Utils = Drequire('game.formationTrain.utils.Utils')
local NCPetUpGrade = class('NCPetUpGrade', PopupBaseView)

function NCPetUpGrade:create(petObj)
    local view = NCPetUpGrade.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCPetUpGrade.ccbi",0,nil,true,
        {"onClickClose", 'onClickUp', 'onClickBigUp'})
    if view:initView(petObj) then
        return view
    end
end

function NCPetUpGrade:initView(petObj)
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.configModel = self.control:getConfigModel()
    self.noticeCenter = self.control:getNoticeCenter()
    self.m_petObj = petObj
    self.petModel:showPetPowerEnd()
    self.m_dataList = self.petModel:getExpItems() -- 经验列表
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self, cellTouch = true, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})
    
    self:updatePetInfo(false)
    self.m_tableView:reloadData()
    --102104=升级
    self.ui.m_titleLabel:setString(getLang('102104'))
    --52237008=提升一级
    --52237009=一键升级
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUp, getLang('52237008'))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBigUp, getLang('52237009'))
    -- power
    if self.control:isOpenNCPower() then
        -- powerNode
        self.m_powerNode = Drequire('game.NightCity.nightPet.view.NCPetPowerNode'):create()
        self.ui.m_nodePower:addChild(self.m_powerNode)
        self.m_powerNode:updateView()
    end
    return true
end

function NCPetUpGrade:updatePetInfo(showPowerAni)
    -- 更新宠物信息
    NCPetBaseInfo:setPetInfo({
        iconPet = self.ui.m_sprFrag,
        exp = {lbl = self.ui.m_lblExpNum, progress = self.ui.m_progress, width = 260 },
        name = self.ui.m_lblName,
        level = self.ui.m_lblLv,
    }, self.m_petObj)
    -- nextLevel
    local nextLv = tonumber(self.m_petObj.level)+1
    local expConfig = self.configModel:getNightPetExpConfigByLevel(nextLv) --下一级的配置
    nextLv = 'Lv.'..nextLv
    if not expConfig then
        nextLv = 'Max'
    end
    self.ui.m_lblLvNext:setString(nextLv)
    -- 禁止
    local upInfo = self.petModel:getPetUpgradeInfo(self.m_petObj)
    self.ui.m_btnUp:setEnabled(upInfo.can)
    self.ui.m_btnBigUp:setEnabled(upInfo.can)

    --显示战力动画
    if PowerCtrl:getInstance():isOpenNightPetPower() then
        local curPower = self.control:getSingleNightPetPower(self.m_petObj)
        if showPowerAni then
            local subPower = curPower - self.curPower
            PowerCtrl:getInstance():showPowerAni(self, subPower)
        end
        self.curPower = curPower
    end
end

function NCPetUpGrade:cellSizeForTable(tab, idx)
    return 104, 120
end

function NCPetUpGrade:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.NightCity.nightPet.view.NCPetUpGradeCell'):create(self.m_petObj)
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function NCPetUpGrade:numberOfCellsInTableView()
    return #self.m_dataList
end

function NCPetUpGrade:tableCellTouched(tab, cell)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local upInfo = self.petModel:getPetUpgradeInfo(self.m_petObj)
    if not upInfo.can then
        LuaController:flyHint("", "", getLang("52237003"))
        return
    end
    cell:reqUpgrade()
end

function NCPetUpGrade:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- close
    self:call('closeSelf')
end

function NCPetUpGrade:checkToolsEmpty()
    -- 检查道具是否为空
    local empty = true
    for i,v in ipairs(self.m_dataList) do
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(v))
        if tinfo and tinfo:call('getCNT')>0 then
            empty = false
            break
        end
    end
    if empty then
        local goItemId = self.configModel:getUpPetGiftId() or ''
        local baseLibaoData = LiBaoController.getInstance():getGoldExchangeItemById(goItemId)
        if table.isNilOrEmpty(baseLibaoData) then
            LuaController:flyHint("", "", getLang("9711429"))
        else
            -- jump
            PopupViewController:call("removeAllPopupView")
            CCCommonUtilsForLua.jumpToTarget(116, goItemId)
        end
    end
    return empty
end

function NCPetUpGrade:onClickUp()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if self:checkToolsEmpty() then
        return
    end
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqUpgrade(self.m_petObj.baseId, 2)
end

function NCPetUpGrade:onClickBigUp()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 一键升级
    if self:checkToolsEmpty() then
        return
    end
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqUpgrade(self.m_petObj.baseId, 3)
end

function NCPetUpGrade:onUpgrade()
    self:updatePetInfo(true)

    self._updateDetail = true
end

function NCPetUpGrade:onPetPower()
    if self.m_powerNode then
        local pos = ccp(self.ui.m_lblLvNext:getPosition())
        local worldPos = self.ui.m_lblLvNext:getParent():convertToWorldSpace(pos)
        self.m_powerNode:updateView(self.m_powerNode:convertToNodeSpace(worldPos))
    end
end

function NCPetUpGrade:onEnter()
    self.noticeCenter:listen(NightCityEvents.NightPetOnUpgrade, self.onUpgrade, self)
    self.control:getNoticeCenter():listen(NightCityEvents.NightPetOnPower, self.onPetPower, self)
end

function NCPetUpGrade:onExit()
    self.noticeCenter:ignoreScope(self)
    if self._updateDetail then
        self.noticeCenter:trigger(NightCityEvents.NightPetUpdateDetail)
    end
end
function NCPetUpGrade:getGuideNode(key)
   if key == "LUA_btn_NightPetUpgrade" then
       return self.ui.m_btnUp
    end
end

return NCPetUpGrade

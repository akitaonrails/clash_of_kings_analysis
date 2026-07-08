-- @Author: yanwei
-- @Date: 2021-07-19 18:08:14
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-19 18:08:14
-- 宠物详情  支持popupinview/popupview两种模式
local Utils = Drequire('game.formationTrain.utils.Utils')
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local NCPetDetailView = class('NCPetDetailView', PopupBaseView)

local ViewType = {
    Detail = 'Detail',  -- 宠物详情
    Preview = 'Preview', -- 预览
}
local SkillType = {
    Base = 1, --基础技能
    Army = 2, --军团技能
}

function NCPetDetailView:create(petInfo, tabIdx)
    -- CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
	local view = NCPetDetailView.new()
	Drequire("game.NightCity.nightPet.view.NCPetDetailView_ui"):create(view, 0)
	if view:initView(petInfo, tabIdx) then
		return view
	end
end

function NCPetDetailView:createWithPetId(baseId, tabIdx)
    -- 根据宠物id创建详情
    local control = NCPetController:getInstance()
    local petInfo = control:getPetModel():getPetListInfo(baseId)
    return NCPetDetailView:create(petInfo, tabIdx)
end

function NCPetDetailView:initView(petInfo, tabIdx)
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local cSize = self.ui.m_nodeSkillList:getContentSize()
		self.ui.m_nodeSkillList:setContentSize(cc.size(cSize.width, cSize.height-Cocos_iPhoneXBottomSpace))
	end
    registerTouchHandler(self)
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.configModel = self.control:getConfigModel()
    self.noticeCenter = self.control:getNoticeCenter()
    self.m_petInfo= petInfo --当前宠物信息
    self.m_skillTab = tabIdx or 1 -- 当前选中的技能页
    self.m_skillList = {} -- 宠物技能数据
    self.curPower = 0

    self.m_skillableView = Utils.createMultiColTableView({parent = self.ui.m_nodeSkillList, owner = self})
    self:updateView()

    self.ui.m_lblBtnUpStage:setString(getLang('52237000'))-- 52237000=突破
    self.ui.m_nodeArrow:setVisible(false)
    -- debug
    self.ui.m_btnModel:setVisible(self.control:isDebug())
    self.ui.m_btnPros:setVisible(self.control:isDebug())
    if self.control:isDebug() then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnModel, "模型")
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnPros, "属性")
    end
    return true
end

function NCPetDetailView:setPower(power)
    self.ui.m_lblPower:setString(CC_CMDITOA(power))
    self.ui.m_sprPower:setPositionX(self.ui.m_lblPower:getPositionX() - self.ui.m_lblPower:getContentSize().width/2 - 10)
end

function NCPetDetailView:updateView()
    --界面类型
    self.m_petObj = self.m_petInfo.petObj
    self.m_baseConfig = self.m_petInfo.baseConfig
    self.m_viewType = ViewType.Preview
    if self.m_petInfo.petObj then
        self.m_viewType = ViewType.Detail
    end

    self:updatePerview()
    self:updateSkill()
end

function NCPetDetailView:showArrow(petList)
    -- 显示箭头
    self.m_petList = petList -- 宠物数据列表
    self.m_curIdx = 1 -- 当前选中的数据
    for i,v in ipairs(petList) do
        if v.baseId == self.m_petInfo.baseId then
            self.m_curIdx = i
            break
        end
    end
    self.ui.m_nodeArrow:setVisible(true)
    self:updateArrow()
end

function NCPetDetailView:updatePerview()
    -- 刷新宠物预览
    local petObj = self.m_petInfo.petObj
    local baseConfig = self.m_baseConfig


    local canUpStage = false
    local petName = getLang(self.m_baseConfig.name)
    if petObj then
        -- 宠物
        if petObj.train == '1' then
            --52236992=（训练中）
            petName = petName..getLang('52236992')
        end
        NCPetBaseInfo:setPetInfo({
            rarity = self.ui.m_lblRarity,
            exp = {lbl = self.ui.m_lblExpNum, progress = self.ui.m_progress, width = 400 },
            stage_frag = self.ui.m_lblFragNum,
        }, petObj)
        self.ui.m_lblLv:setString(petObj.level)
        -- 52236995=魔宠类型
        -- 52236996=成长阶段
        -- 52236997=等级上限
        local tpeName = NCPetBaseInfo:getPetTypeName(petObj.baseConfig.pet_type)
        self.ui.m_lblPetType:setString(tpeName) -- getLang('52236995')..':'..
        local stageName = NCPetBaseInfo:getPetStageName(petObj.stage)
        local maxStage = tonumber(self.m_baseConfig.max_stage)
        local ext = ''
        if tonumber(petObj.stage)>=maxStage then
            ext = getLang('169814')-- 169814=（max)
        end
        self.ui.m_lblPetStage:setString(stageName..ext) -- getLang('52236996')..':'..
        local stageConfig = self.configModel:getNightPetStageExpConfigByStage(petObj.stage)
        self.ui.m_lblPetLvMax:setString(getLang('52236997')..':'..stageConfig.unlock_level)

        local upStageInfo = self.petModel:getPetUpStageInfo(petObj)
        canUpStage = upStageInfo.canStage

        self:updatePower()
    else
        self.ui.m_nodePower:setVisible(false)
        --52236993=（未获得）
        petName = petName..getLang('52236993')
        --lv
        local clip = tolua.cast(self.ui.m_progress, "ClippingRectangleNode")
        local rect = clip:getClippingRegion()
        rect.width = 400
        clip:setClippingRegion(rect)
        
        -- 碎片
        local maxStage = baseConfig.max_stage
        local stageInfo = self.configModel:getNightPetStageExpConfigByStage(maxStage)
        self.ui.m_lblLv:setString(stageInfo.unlock_level)
        self.ui.m_lblExpNum:setString('Max'..'/'..'Max')

        local tpeName = NCPetBaseInfo:getPetTypeName(baseConfig.pet_type)
        self.ui.m_lblPetType:setString(tpeName)
        local stageName = NCPetBaseInfo:getPetStageName(maxStage)
        self.ui.m_lblPetStage:setString(stageName)
        self.ui.m_lblPetLvMax:setString(getLang('52236997')..':'..stageInfo.unlock_level)
        -- stage
        local temp = {
            stage = maxStage,
            level = stageInfo.unlock_level,
            baseConfig = self.m_baseConfig
        }
        local info = self.petModel:getPetUpStageInfo(temp)
        self.ui.m_lblFragNum:setString(info.curFrag..'/'..info.needFrag)
    end
    --标题
    self.ui.m_titleTxt:setString(petName)
    self:setTitleName(petName)
    -- pet model
    self.ui.m_nodePet:removeAllChildren()
    local aniNode = NCPetBaseInfo:getPetAnimation(baseConfig)
    if aniNode then
        self.ui.m_nodePet:addChild(aniNode)
    end
    -- stage
    -- self.ui.m_btnUpStage:setEnabled(canUpStage)
    -- CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprBtnUpStage, not canUpStage)
    NCPetBaseInfo:setPetIcon(self.ui.m_sprFrag, baseConfig.icon)
    self.ui.m_nodeItem:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(tonumber(baseConfig.item), self.ui.m_nodeItem, cc.size(100, 100))
    if self._stageParticleNode then
        self._stageParticleNode:setVisible(false)
    end
    if canUpStage then
        local particle = self:getPetStageParticle()
        particle:setVisible(true)
    end
end

function NCPetDetailView:updatePower()
    if self.m_petInfo.petObj and PowerCtrl:isOpenNightPetPower() then
        self.ui.m_nodePower:setVisible(true)
        local power = self.control:getSingleNightPetPower(self.m_petInfo.petObj)
        self:setPower(power)
        self.curPower = power
    end
end

function NCPetDetailView:updateArrow()
    -- 刷新箭头
    self.m_curIdx = math.min(self.m_curIdx, #self.m_petList)
    self.m_curIdx = math.max(self.m_curIdx, 1)
    self.ui.m_btnLeft:setVisible(self.m_curIdx~=1)
    self.ui.m_btnRight:setVisible(self.m_curIdx~=#self.m_petList)
    self.m_petInfo = self.m_petList[self.m_curIdx]
end

function NCPetDetailView:updateSkill()
    -- 刷新技能
    -- tab
    for i = 1, 2 do
        self.ui['m_btnTab'..i]:setEnabled(i ~= self.m_skillTab)
    end
    local petObj = self.m_petInfo.petObj
    if not petObj then
        petObj = {baseConfig = self.m_baseConfig}
    end
    self.m_armySkillObj = self.petModel:getArmySkill(petObj)
    self.m_openArmySkill = self.control:isOpenArmySkill()
    if not self.m_armySkillObj then
        self.m_openArmySkill = false
    end
    self.ui.m_lockArmySkill:setVisible(not self.m_openArmySkill )
    self.ui.m_armySkill_redPoint:setVisible(self.m_openArmySkill and self.petModel:checkArmySkillRedPoint(petObj))
    -- skill
    if self.m_skillTab == SkillType.Base then
        self.ui.m_nodeStage:setVisible(true)
        self.ui.m_nodeBaseSkill:setVisible(true)
        self.ui.m_nodeArmySkill:setVisible(false)
        local skillGroup = self.petModel:getPetSkillList(petObj)
        self.m_skillList = skillGroup[self.m_skillTab]
        self.m_skillableView:reloadData()
    else
        self.ui.m_nodeStage:setVisible(false)
        self.ui.m_nodeBaseSkill:setVisible(false)
        self.ui.m_nodeArmySkill:setVisible(true)
        self:updateArmySkill()
    end
end

function NCPetDetailView:updateArmySkill()
    -- 军团技能
    if not self.m_armySkill then
        local conSize = self.ui.m_nodeArmySkill:getContentSize()
        self.m_armySkill = Drequire('game.NightCity.nightPet.view.NCPetArmySkillNode'):create(conSize)
        self.ui.m_nodeArmySkill:addChild(self.m_armySkill)
    end
    self.m_armySkill:updateView(self.m_petInfo)
end

function NCPetDetailView:getPetStageParticle()
    -- 进阶粒子
    if self._stageParticleNode then
        return self._stageParticleNode
    end
    self._stageParticleNode = cc.Node:create()
    self.ui.m_nodeUpStage:addChild(self._stageParticleNode)
    for i = 0, 2 do
        local resName = string.format("QueueGlow_%d", i)
        local particle = ParticleController:call("createParticle", resName)
        if particle then
            self._stageParticleNode:addChild(particle)
        end
    end
    return self._stageParticleNode
end

function NCPetDetailView:onTouchBegan(x, y)
    if not self.m_currRotation then
        return false
    end
    self.m_lastPos = cc.p(x, y)
    if touchInside(self.ui.m_touchPreview, x, y) then
        return true
    end
end

function NCPetDetailView:onTouchMoved(x, y)
    local dx = x-self.m_lastPos.x
    self.m_currRotation.y = self.m_currRotation.y+dx
    self.m_petModel:call("GetModel"):call("setRotation3D", self.m_currRotation)
    self.m_lastPos = cc.p(x, y)
end

function NCPetDetailView:onTouchEnded(x, y)
    
end

function NCPetDetailView:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx>#self.m_skillList then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.NightCity.nightPet.view.NCPetDetailSkillCell'):create()
	end
	cell:refreshCell(self.m_skillList[dataIdx], idx, self.m_petObj);
    if self.m_viewType == ViewType.Preview then
        cell:setPreview()
    end
	return cell
end

function NCPetDetailView:numberOfCellsInTableView(tab)
	-- 一共多少cell
	return math.ceil(#self.m_skillList/2)
end

function NCPetDetailView:numberOfGridsInCell(tab)
	-- 一个cell有几个grade
	return 2
end

function NCPetDetailView:gridSizeForTable(tab, idx)
	-- 每个grade的size
	return 320, 200
end

function NCPetDetailView:onClickBack()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 返回
    self:call('closeSelf')
end

function NCPetDetailView:onClickLeft()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 箭头
    self.m_skillTab = 1
    self.m_curIdx = self.m_curIdx-1
    self:updateArrow()
    self:updateView()
end

function NCPetDetailView:onClickRight()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 箭头
    self.m_skillTab = 1
    self.m_curIdx = self.m_curIdx+1
    self:updateArrow()
    self:updateView()
end

function NCPetDetailView:onClickInfor()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 说明
    -- 52236982=魔宠
    local view = Drequire('game.NightCity.nightPet.view.NCPetDialog'):create({title = getLang('52236982')})
    view:showPetDesc(self.m_baseConfig)
    PopupViewController:addPopupView(view)
end

function NCPetDetailView:onClickUpGrade()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 升级
    -- 52237003=已达到最大等级
    if self.m_viewType == ViewType.Detail then
        local upgrageInfo = self.petModel:getPetUpgradeInfo(self.m_petInfo.petObj)
        if not upgrageInfo.can then
            LuaController:flyHint("", "", getLang("52237003"))
            return
        end
    else
        LuaController:flyHint("", "", getLang("52237003"))
        return
    end
    -- 138078=继续 149906=关闭
    local function showUpgradeView()
        -- yes
        local view = Drequire('game.NightCity.nightPet.view.NCPetUpGrade'):create(self.m_petInfo.petObj)
        PopupViewController:addPopupView(view)
    end
    if self.m_petInfo.petObj.train == '1' then
        -- 宠物无法使用升级药水，在宠物详情界面点击“升级按钮”弹出tip提示，宠物正在训练，无法使用升级药水。(字典号：52237250)
        LuaController:flyHint("", "", getLang("52237250"))
    else
        showUpgradeView()
    end
end

function NCPetDetailView:onClickUpStage()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local stageName = self.m_baseConfig and NCPetBaseInfo:getPetStageName(self.m_baseConfig.max_stage) or ""
    -- 进阶
    -- 突破按钮不置灰，可点击，弹出tip   52237394=魔物碎片不足，无法进行突破。宠物满级时，弹出tip，   52237395=魔物已是完全体，无法再进行突破。
    if not self.m_petObj then
        LuaController:flyHint("", "", getLang("52237395",stageName))
        return
    end
    if self.m_petObj.train == '1' then
        --宠物无法进行突破，在宠物详情界面点击“突破按钮”弹出tip提示，宠物正在训练，无法进行突破。(字典号：52237251)"
        LuaController:flyHint("", "", getLang("52237251"))
        return
    end
    local upStageInfo = self.petModel:getPetUpStageInfo(self.m_petObj)
    if not upStageInfo.canStage then
        local dialog = getLang('52237394')
        if upStageInfo.max then
            dialog = getLang('52237395',stageName)
        end
        LuaController:flyHint("", "", dialog)
        return
    end

    local petObj = self.m_petObj
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqUpStage(petObj.baseId)
end

function NCPetDetailView:onClickBaseSkill()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 基础技能
    self.m_skillTab = 1
    self:updateSkill()
end

function NCPetDetailView:onClickAllianceSkill()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 军团技能
    if not self.m_openArmySkill then
        -- 102192=功能未开启，敬请期待
        LuaController:flyHint("", "", getLang("102192"))
        return
    end
    self.m_skillTab = 2
    self:updateSkill()
end

function NCPetDetailView:onClickModel()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local petNode = self.ui.m_nodePet:getChildren()[1]
    local view = Drequire('game.NightCity.nightPet.NCPetModelDebug'):create(petNode)
    PopupViewController:addPopupView(view)
end

function NCPetDetailView:onClickPros()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 属性
    local view = Drequire('game.NightCity.nightPet.NCPetProsDebug'):create()
    PopupViewController:addPopupView(view)
    view:showPetPros(self.m_petObj)
end

function NCPetDetailView:onUpStage(tbl)
    local view = Drequire('game.NightCity.nightPet.view.NCPetUpStage'):create(self.m_petInfo.petObj)
    PopupViewController:addPopupView(view)

    --显示战斗力飘窗动画
    if self.m_petInfo.petObj and PowerCtrl:isOpenNightPetPower() then
        local power = self.control:getSingleNightPetPower(self.m_petInfo.petObj)
        local subPower = power - self.curPower
        view:showPowerAni(subPower)
    end
    
    self:updateView()
    self._updateList = true
end

function NCPetDetailView:onUpdate()
    -- 刷新
    self:updateView()
    self._updateList = true
end

function NCPetDetailView:onUpdateSkill()
    -- 刷新技能
    self:updateSkill()
    self:updatePower()
    -- 刷新碎片数量
    NCPetBaseInfo:setPetStageFragment(self.ui.m_lblFragNum, self.m_petObj)
end

function NCPetDetailView:onEnter()
    self.noticeCenter:listen(NightCityEvents.NightPetUpdateDetail, self.onUpdate, self)
    self.noticeCenter:listen(NightCityEvents.NightPetUpdateDetailSkill, self.onUpdateSkill, self)
    self.noticeCenter:listen(NightCityEvents.NightPetOnUpStage, self.onUpStage, self)
    
end

function NCPetDetailView:onExit()
    self.noticeCenter:ignoreScope(self)

    if self._updateList then
        self.noticeCenter:trigger(NightCityEvents.NightPetUpdateList)
    end
end
function NCPetDetailView:getGuideNode(key)
   if key == "LUA_btn_NightPetAdd" then
      return self.ui.m_btnAddExp
    end
end

return NCPetDetailView

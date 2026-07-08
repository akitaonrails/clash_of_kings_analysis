-- @Author: yanwei
-- @Date: 2021-11-09 11:40:30
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-11-09 11:40:30
-- 英雄关联宠物
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local NCPetHeroList = class('NCPetHeroList', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local ArmySkillState = {
    Active = 0, --激活
    UpGrade = 1, -- 升级
    UpStage = 2, -- 进化
    Max = 3 -- 最大
}

function NCPetHeroList:create(heroId)
    NCPetController:getInstance():loadRes()
	local view = NCPetHeroList.new()
	Drequire("game.NightCity.nightPet.hero.NCPetHeroList_ui"):create(view, 0)
	if view:initView(heroId) then
		return view
	end
end

function NCPetHeroList:initView(heroId)
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.m_heroId = heroId
    self.m_dataList = {}
    self.m_selectInfo = {}
    self.m_tableView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})
    self.m_scrollView = Utils.createScrollView(self.ui.m_nodePros)

    return true
end

function NCPetHeroList:updateView()
    -- 刷新view
    if not self.m_selectInfo.petObj then
        local default = self.petModel:getPetObjByHeroId(self.m_heroId) or self.m_dataList[1]
        self.m_selectInfo.petObj = default -- default
    end
    Utils.reloadData(self.m_tableView.m_tableView)
    self:updateArmySkill()
end

function NCPetHeroList:updateArmySkill()
    -- 刷新技能
    local petObj = self.m_selectInfo.petObj
    if not petObj then
        return
    end
    self.m_armySkillInfo = self.petModel:getArmySkill(petObj)
    self.m_armySkillState = self.petModel:getArmySkillState(petObj)

    self.m_armySkillInfo = self.petModel:getArmySkill(petObj)
    self.m_armySkillState = self.petModel:getArmySkillState(petObj)
    -- title
    -- 52237456=未激活
    -- 52237457=1阶段
    -- 52237458=2阶段
    -- 52237459=3阶段
    local groupConfig = self.m_armySkillInfo.groupConfig
    local title = {getLang(groupConfig.name), '('}
    local skillState = self.m_armySkillState.state
    if skillState == ArmySkillState.Active then
        table.insert(title, getLang('52237456'))
    else
        local stageDesc = {'52237457', '52237458', '52237459'}
        table.insert(title, getLang(stageDesc[self.m_armySkillState.nowStage]))
    end
    table.insert(title, ')')
    self.ui.m_lblSkillName:setString(table.concat(title, ''))
    self.ui.m_lblDesc:setString(getLang('52237460')) -- 52237460=与英雄签订契约后获得以下属性
    -- skill
    local armySkill = self.m_armySkillInfo.armySkill
    if not armySkill then
        armySkill = {
            level = 1,
            groupId = self.m_armySkillInfo.groupId
        }
    end
    NCPetBaseInfo:setPetSkillInfo({
        icon_skill = self.ui.m_sprIcon,
    }, armySkill)
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprIcon, skillState == ArmySkillState.Active)
    local skillStage = self.m_armySkillState.nowStage
    local kuang = {
        [2] = 'chongwu_biankuang_07',
        [3] = 'chongwu_biankuang_06'
    }
    local show_kuang = kuang[skillStage]
    self.ui.m_sprIconKuang:setVisible(not not show_kuang)
    if show_kuang then
        self.ui.m_sprIconKuang:setSpriteFrame(CCLoadSprite:call("loadResource", show_kuang..'.png'))
    end
    -- desc
    -- 52237460=与英雄签订契约后获得以下属性
    self.ui.m_lblDesc:setString(getLang('52237460'))
    self:updatePros()
    -- button
    self.ui.m_nodeBtn1:setPositionX(200)
    self.ui.m_nodeBtn2:setPositionX(440)
    self.ui.m_nodeBtn1:setVisible(true)
    self.ui.m_nodeBtn2:setVisible(true)
    self.ui.m_btn2:setEnabled(true)
    self.ui.m_btn1._action = ''
    self.ui.m_btn2._action = ''
    local heroInfo = HeroManager.getHeroInfoById(self.m_heroId)
    if skillState == ArmySkillState.Active then
        -- 激活
        self.ui.m_nodeBtn1:setVisible(false)
        self.ui.m_nodeBtn2:setPositionX(320)
        self.ui.m_lblBtn2:setString(getLang('52237475')) --52237475=前往激活
        self.ui.m_btn2._action = 'jump'
    else
        if skillState == ArmySkillState.Max then
            -- 满级
            self.ui.m_btn2:setEnabled(false)
            self.ui.m_lblBtn2:setString(getLang('52237478')) --52237478=已满级
        else
            self.ui.m_lblBtn2:setString(getLang('52237474')) --52237474=前往升级
            self.ui.m_btn2._action = 'jump'
        end
        local nightPet = heroInfo:getNightPet()
        if petObj.baseId == nightPet then
            -- 卸下
            self.ui.m_lblBtn1:setString(getLang('52237477')) --52237477=卸下
            self.ui.m_btn1._action = 'unbind'
        else
            -- 携带
            self.ui.m_lblBtn1:setString(getLang('52237473')) --52237473=携带
            self.ui.m_btn1._action = 'bind'
        end
    end

end

function NCPetHeroList:updatePros()
    -- 属性
    local container = self.m_scrollView:getContainer()
    container:removeChildByTag(100)
    local root = cc.Node:create()
    container:addChild(root)
    root:setTag(100)

    local size = self.ui.m_nodePros:getContentSize()
    local normalColor = cc.c3b(179,207,254)
    local pos = cc.p(0, 0)
    local space = 5
    local dealHead = function (dialog)
        -- 处理标题
        local lbl = cc.Label:create()
        lbl:setString(getLang(dialog))
        lbl:setAnchorPoint(cc.p(0,0))
        lbl:setSystemFontSize(20)
        lbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        lbl:setDimensions(size.width,0)
        pos.y = pos.y-lbl:getContentSize().height
        lbl:setPosition(pos)
        root:addChild(lbl)
        pos.y = pos.y-space
    end
    local dealPros = function (pros)
        --处理内容
        if table.isNilOrEmpty(pros) then
            return
        end
        for i, v in ipairs(pros) do
            local lbl = cc.Label:create()
            lbl:setString(getLang(v.dialog, unpack(v.params)))
            lbl:setAnchorPoint(cc.p(0,0))
            lbl:setColor(normalColor)
            lbl:setSystemFontSize(18)
            lbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
            lbl:setDimensions(size.width,0)
            pos.y = pos.y-lbl:getContentSize().height
            lbl:setPosition(pos)
            root:addChild(lbl)
            pos.y = pos.y-space
        end
    end
    -- 350117=属性加成
    local armySkill = self.m_armySkillInfo.armySkill
    local level = 1
    if armySkill then
        level = tonumber(armySkill.level)
    end
    dealHead('350117')
    local pros = self.petModel:getArmySkillDes(self.m_armySkillInfo.groupId, level)
    dealPros(pros)
    -- scrollview
    root:setPosition(cc.p(0, -pos.y))
    local viewSize = self.m_scrollView:getViewSize()
    local contentSize = cc.size(viewSize.width, -pos.y)
    self.m_scrollView:setContentSize(contentSize)
    self.m_scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function NCPetHeroList:gridAtIndex(tab, idx)
    -- body
    local dataIdx = idx+1
	if dataIdx>#self.m_dataList then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.NightCity.nightPet.hero.NCPetHeroItem'):create(self.m_selectInfo)
	end
	cell:refreshItem(self.m_dataList[dataIdx], idx);
	return cell
end

function NCPetHeroList:numberOfCellsInTableView(tab, idx)
    -- body
    return math.ceil(#self.m_dataList/4)
end

function NCPetHeroList:numberOfGridsInCell(tab, idx)
    -- body
    return 4
end

function NCPetHeroList:gridSizeForTable(tab, idx)
    -- body
    return 160, 184
end

function NCPetHeroList:onClickInfor()
    -- 详情
    local petObj = self.m_selectInfo.petObj
    if not petObj then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.NightCity.nightPet.view.NCPetArmySkillDetail'):create(petObj.baseId)
    PopupViewController:addPopupView(view)
end

function NCPetHeroList:onClickBtn1(pSender)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 左按钮
    local action = pSender._action
    local cmdManager = self.control:getCmdManager()
    local petObj = self.m_selectInfo.petObj
    local baseId = petObj.baseId
    if action == 'bind' then
        if petObj.heroId then
            -- 52237476=已有英雄携带该魔物，是否替换携带？
            local params = {
                content = getLang('52237476'),
                btns = {
                    {
                        callback = function ()
                            cmdManager:reqPetHeroBind(self.m_heroId, baseId)
                        end
                    },
                    {}
            }}
            local view = Drequire('game.NightCity.nightPet.view.NCPetDialog'):create(params)
            PopupViewController:addPopupView(view)
        else
            cmdManager:reqPetHeroBind(self.m_heroId, baseId)
        end
    else
        cmdManager:reqPetHeroUnbind(self.m_heroId, baseId)
    end
end

function NCPetHeroList:onClickBtn2(pSender)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 右按钮
    local action = pSender._action
    if action == 'jump' then
        local baseId = self.m_selectInfo.petObj.baseId
        local view = Drequire('game.NightCity.nightPet.view.NCPetDetailView'):createWithPetId(baseId, 2)
        PopupViewController:addPopupInView(view)
    end
end

function NCPetHeroList:onSelectItem()
    -- select item
    self:updateView()
end

function NCPetHeroList:onBindHero(tbl)
    -- 绑定宠物
    self:updateView()
end

function NCPetHeroList:onUnbindHero(tbl)
    -- 解绑宠物
    self:updateView()
end

function NCPetHeroList:onEnter()
    -- body
    self.control:getNoticeCenter():listen(NightCityEvents.NightPetHeroSelectItem, self.onSelectItem, self)
    self.control:getNoticeCenter():listen(NightCityEvents.NightPetOnBindHero, self.onBindHero, self)
    self.control:getNoticeCenter():listen(NightCityEvents.NightPetOnUnbindHero, self.onUnbindHero, self)

    self.m_dataList = self.petModel:getHeroPetList(self.m_heroId)
    self:updateView()

    self.ui.m_titleTxt:setString(getLang('52237472')) --52237472=请选择携带的魔物
    self:setTitleName(getLang('52237472'))
end

function NCPetHeroList:onExit()
    -- body
    self.control:getNoticeCenter():ignoreScope(self)
end

return NCPetHeroList
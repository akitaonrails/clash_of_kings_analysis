--[[ 
    新选文明界面
    2019.7.11   Awen
 ]]
local RaceSettingView2 = class("RaceSettingView2", function() return PopupBaseView:call("create") end)

--[[ 
    showType：0:从文明圣殿进入  1:引导进入选文明  2:重启游戏时选文明
    curSelectType：当前选择类型
 ]]
function RaceSettingView2:create(showType, curSelectType)
    local ret = RaceSettingView2.new()
    Drequire("game.civilization.race2.RaceSettingView2_ui"):create(ret, 1)
    if ret:initView(showType, curSelectType) == false then
      return nil
    end
    return ret
end

function RaceSettingView2:initView(showType, curSelectType)
    if FunOpenController:isUnlock("fun_changeCiv", true) == false then
        return false
    end
    
    Dprint('RaceSettingView2:initView', showType, curSelectType)
    CCLoadSprite:call("loadDynamicResourceByName", "race_base")
	CCLoadSprite:call("loadDynamicResourceByName", "race_base2")
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("civilization")
    if not _xmlData then
        Dprint("RaceSettingView2 m_xmlData error !")
        return false
    end

    self.m_showType = showType or 0
    self.v_curType = curSelectType or 1

    self.v_data = {}
    local _isOpenChinaCiv = CCCommonUtilsForLua:isFunOpenByKey("china_civilization")
    local _isOpenArabCiv = CCCommonUtilsForLua:isFunOpenByKey("arab_civilization")
    for k, v in pairs(_xmlData) do
        local _type = atoi(v.type)
        if (_type < 4) or (_type == 4 and _isOpenChinaCiv) or (_type == 5 and _isOpenArabCiv) then
            local _isSelect = _type == self.v_curType
            table.insert(self.v_data, {type=v.type, parent=self, desc2=v.desc2, unlock=v.unlock, name=v.name, isSelect=_isSelect})
        end
    end
    table.sort(self.v_data, function(a, b)
        return atoi(a.type) < atoi(b.type)
    end)

    if self.v_curType > #self.v_data then
        self.v_curType = #self.v_data
    end
    self.v_curCivData = self.v_data[self.v_curType]
    if not self.v_curCivData then
        Dprint("RaceSettingView2 m_xmlData first data error !")
        return false
    end
    

    -- 是否显示关闭按钮
    self.ui.m_btnClose:setVisible(self.m_showType == 0)
    
    -- 道具图标
    local _itemIcon = CCCommonUtilsForLua:getPropById(tostring(CivilizationController.m_changeNeedItemId), "icon")
    local _itemSpr = CCLoadSprite:createSprite(_itemIcon .. ".png")
    if _itemSpr then
        self.ui.m_nodeItem:addChild(_itemSpr)
        CCCommonUtilsForLua:call("setSpriteMaxSize", _itemSpr, 37, true)
    end
    
    -- 底部列表
    self.ui:setTableViewDataSource("m_tableView", self.v_data)
    self.ui.m_tableView:setContentOffset(cc.p(-210, 0))

    self:refreshUI()
    return true;
end

function RaceSettingView2:refreshParticle()
    local nowType = 1
    if self.v_curCivData.type then
        nowType = atoi(self.v_curCivData.type)
    end
    self.ui.m_nodeParticle:removeAllChildren()
    if nowType < 5 then
        local partileTbl = {
            {{300, 0},{320,-250},{330,50},{210, 35}},
            {{635, 1150},{334, 115},{692, 1147},{637, 128}},
            {{320, 586},{320, 594},{791, 880}},
            {{0,0}}
        }
        local nameTbl = {"zhongshiji", "weijing", "riben", "huaxia"}
        for i, par in pairs(partileTbl[nowType]) do
            if nameTbl[nowType] == "huaxia" then 
                break
            end
            local particle = ParticleController:call("createParticle", nameTbl[nowType]..i)
            particle:setPosition(cc.p(par[1] - 320, par[2] - 568))
            particle:setContentSize(cc.size(9999, 9999))
            self.ui.m_nodeParticle:addChild(particle)
        end
    end
end

-- 刷新城楼
function RaceSettingView2:refreshTower()
    for i = 1,#self.v_data  do
        if self.ui["m_nodeCiv"..i] then
            self.ui["m_nodeCiv"..i]:setVisible(self.v_curType == i)
        end
    end
 
    local nameTbl = {"civil_mid_", "civil_vik_", "civil_jp_", "civil_cn_", "civil_arab_"}
    local particleNum = 3

    Dprint('RaceSettingView2:refreshTower', self.v_curType)
    if self.ui['m_nodeCiv'..self.v_curType..'Par1'] then
        Dprint('RaceSettingView2:refreshTower1', self.v_curType)
        self.ui['m_nodeCiv'..self.v_curType..'Par1']:removeAllChildren()
        for i=1,particleNum do
            local particle = ParticleController:call("createParticle", nameTbl[self.v_curType]..i)
            if particle then
                particle:setPosition(cc.p(0, 0))
                particle:setContentSize(cc.size(9999, 9999))
                self.ui['m_nodeCiv'..self.v_curType..'Par1']:addChild(particle)
            end
        end
    end
    if self.ui['m_nodeCiv'..self.v_curType..'Par2'] then
        self.ui['m_nodeCiv'..self.v_curType..'Par2']:removeAllChildren()
        for i=1,particleNum do
            local particle = ParticleController:call("createParticle", nameTbl[self.v_curType]..i)
            if particle then
                particle:setPosition(cc.p(0, 0))
                particle:setContentSize(cc.size(9999, 9999))
                self.ui['m_nodeCiv'..self.v_curType..'Par2']:addChild(particle)
            end
        end
    end
end
--刷新等级
function RaceSettingView2:refreshLevel()
    CivilizationController:setCivilizationPrestige(CivilizationController.allCivPrestige[self.v_curType])
    local curPrestige = CivilizationController:getCivilizationPrestige()
    local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
    local data = CivilizationController:getReputationLevelDatabyPoint(curPrestige)
    if data then 
        if data.value then
            local str =string.join("",getLang(data.dialog),getLang(data.value)," (lv.",level,")")
            self.ui.m_levelLabel:setString(str)
        else
            local str =string.join("", getLang(data.dialog)," (lv.",level,")")
            self.ui.m_levelLabel:setString(str)
        end
    end
    local levelCount =tonumber(level)
    --
    if levelCount>=0 and levelCount<=5 then   --白         
        self.ui.m_levelLabel:setColor(cc.c3b(255, 255, 255))
    elseif levelCount>=6 and levelCount<=11 then  --绿
        self.ui.m_levelLabel:setColor(cc.c3b(132, 233, 170))
    elseif levelCount>=12 and levelCount<=17 then   --蓝
        self.ui.m_levelLabel:setColor(cc.c3b(61, 164, 198))
    elseif levelCount>=18 and levelCount<=23 then   --紫
        self.ui.m_levelLabel:setColor(cc.c3b(156, 100, 174))
    elseif levelCount>=24 and levelCount<=29 then   --橙
        self.ui.m_levelLabel:setColor(cc.c3b(208, 124, 68))
    elseif levelCount == 30 then    --金
        self.ui.m_levelLabel:setColor(cc.c3b(255, 226, 65))
    end
end

-- 刷新人物
function RaceSettingView2:refreshPerson()
    self.ui.m_nodePerson:removeAllChildren()
    local spineName = ""
    if self.v_curType == 1 then
        spineName = "race_mid"
    elseif self.v_curType == 2 then
        spineName = "race_vik"
    elseif self.v_curType == 3 then
        spineName = "race_jp"
    elseif self.v_curType == 4 then 
        spineName = "race_china"
    elseif self.v_curType == 5 then 
        spineName = "race_arab"
    end
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath..spineName..".atlas"
    local skin_json = rootPath..spineName..".json"
    if cc.FileUtils:getInstance():isFileExist(skin_json) and cc.FileUtils:getInstance():isFileExist(skin_file)
        then
        local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if animationObj then
            animationObj:setAnimation(0, "animation", true)
            animationObj:setContentSize(cc.size(99999, 99999))
            if kingSpr then
                animationObj:setZOrder(-10)
            end
            if self.v_curType == 4 then
                animationObj:setScale(0.6)
            elseif self.v_curType == 2 or self.v_curType == 3 then
                animationObj:setScaleX(-0.7)
                animationObj:setScaleY(0.7)
            else
                animationObj:setScale(0.7)
            end
            if self.v_curType == 5 then 
                animationObj:setPositionY(-200)
            end
            self.ui.m_nodePerson:addChild(animationObj)
        end
    end    
end

function RaceSettingView2:refreshUI()
    self.v_curCivData = self.v_data[self.v_curType]
    if not self.v_curCivData then
        Dprint("RaceSettingView2 m_xmlData first data error !")
        return
    end
    self:refreshParticle()
    if self.v_curCivData.unlock and self.v_curCivData.unlock == true then
        self.ui.m_nodeUnlock:setVisible(true)
        self.ui.m_nodeSelect:setVisible(false)
        return
    else
        self.ui.m_nodeUnlock:setVisible(false)
        self.ui.m_nodeSelect:setVisible(true)
    end

    if self.v_curCivData.type then
        local curType = CivilizationController:getCivilizationType()
        local nowType = tonumber(self.v_curCivData.type) or 1
        Dprint('RaceSettingView2:refreshUI', curType, nowType, GlobalData:call("getPlayerInfo"):call("getCivilizationType"), self.m_showType)
        self.ui.m_labelSelect:setString(getLang("190055"))  --190055=选择
        if curType == 0 and self.m_showType ~= 0 then    --当前还未选择过文明
            self.ui.m_nodeCost:setVisible(false)
            self.ui.m_labelSelect:setPositionY(self.ui.m_nodeCost:getPositionY())
            self.ui.m_labelSelect:setSystemFontSize(22)
            self.ui.m_btnSelect:setEnabled(true)
        elseif curType == nowType then    --领主当前文明与选择的文明一致
            self.ui.m_nodeCost:setVisible(false)
            self.ui.m_labelSelect:setPositionY(self.ui.m_nodeCost:getPositionY())
            self.ui.m_labelSelect:setSystemFontSize(22)
            self.ui.m_labelSelect:setString(getLang("5530085")) --5530085=已选择
            self.ui.m_btnSelect:setEnabled(false)
        else
            self.ui.m_nodeCost:setVisible(true)
            self.ui.m_labelSelect:setPositionY(self.ui.m_nodeCost:getPositionY() + 14)
            self.ui.m_labelSelect:setSystemFontSize(20)
            local _tinfo = ToolController:call("getToolInfoForLua", tonumber(CivilizationController.m_changeNeedItemId))
            local _itemCount = 0
            if _tinfo then
                _itemCount = _tinfo:call("getCNT") or 0
            end
            local _changeCost =  CC_CMDITOA(_itemCount).."/"..CC_CMDITOA(CivilizationController.m_changeNeedItemNum)
            self.ui.m_numLabel:setString(_changeCost)
            self.m_hasCurItem = _itemCount
            self.ui.m_btnSelect:setEnabled(true)
        end

        self.ui.m_lableDesc:setString(getLang(self.v_curCivData.desc2))
        -- 城楼
        self:refreshTower()

        -- 人物
        self:refreshPerson()

        -- 等级
        self:refreshLevel()
    end
end

function RaceSettingView2:onEnter()
    registerScriptObserver(self, self.getDataBack, "Race_Setting_Refresh")
    registerScriptObserver(self, self.refreshUI, PAYMENT_COMMAND_RETURN)
    if self.m_showType ~= 0 then
        CCCommonUtilsForLua:call("setHardExitEnabled" , false)
    end
end

function RaceSettingView2:onExit()
    unregisterScriptObserver(self, "Race_Setting_Refresh")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.m_showType ~= 0 then
        CCCommonUtilsForLua:call("setHardExitEnabled" , true)
    end
end

-- 点击选择
function RaceSettingView2:onClickBtnSelect()
    local curType = CivilizationController:getCivilizationType()
    local text = ""
    local nowType = tonumber(self.v_curCivData.type) or 1
    if curType == 0 then
        text = getLang("5530002", getLang(self.v_curCivData.name))
    else
        if curType ~= nowType and self.m_hasCurItem < CivilizationController.m_changeNeedItemNum then
            local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
            local view = ItemGetMethodView:create(tonumber(CivilizationController.m_changeNeedItemId))
            if view then
                PopupViewController:call("addPopupView", view)
            else
                local name = CCCommonUtilsForLua:getPropById(tostring(CivilizationController.m_changeNeedItemId), "name")
                --5530030=您没有足够的{0}，无法切换文明
                local text = getLang("5530030", getLang(name))
                local dia = YesNoDialog:call("show", text)
            end
            return
        end
        local value = CivilizationController.m_changePercent - CCCommonUtilsForLua:call("getEffectValueByNum",2284) or 0
        if value < 0 then
            value = 0
        end
        text = getLang("5530003", value, getLang(self.v_curCivData.name))
        --2284：切换文明消耗声望降低
    end
    -- 5530027=您将选择{0}作为您的新文明，确认选择该文明？
    -- 10000225=文明选择后，切换文明需要使用专属道具，请您谨慎选择。
    -- 5530028=切换文明会降低{0}%当前文明声望（不会降低声望等级）。您将选择{1}作为您的新文明，确认选择该文明？
    if nowType == 1 or IFDDNodeBase:call("IsDownOk", "race_"..(nowType - 1)) then
        if curType == 0 then
            text = getLang("10000225", getLang(self.v_curCivData.name))
        else
            local value = CivilizationController.m_changePercent - CCCommonUtilsForLua:call("getEffectValueByNum",2284) or 0
            if value < 0 then
                value = 0
            end
            text = getLang("5530028", value, getLang(self.v_curCivData.name))
            --2284：切换文明消耗声望降低
        end
    end
    local function confirmFunc()
        self.ui.m_btnSelect:setEnabled(false)
        CivilizationController:setRace(nowType, self.m_showType)
    end
    YesNoDialog2(getLang(self.v_curCivData.name), text, confirmFunc)
end

-- 点击关闭
function RaceSettingView2:onClickBtnClose(  )
    self:call("closeSelf")
end

-- 点击
function RaceSettingView2:onClickItem(type)
    Dprint('RaceSettingView2:onClickItem', type, self.v_curType)
    local _selectType = atoi(type)
    if _selectType ~= self.v_curType then
        self.v_curType = _selectType
        self:refreshUI()
        CCSafeNotificationCenter:postNotification("RaceSettingCell2:refresh", CCInteger:create(self.v_curType))
    end
end

function RaceSettingView2:getDataBack( tbl )
    local data = dictToLuaTable(tbl)
    dump(data, 'RaceSettingView2:getDataBack')
    if data.success == "1" then
        local nowType = tonumber(self.v_curCivData.type) or 1
        CivilizationController:setCivilizationType(nowType)
        CivilizationController:getPrestigeDonateInfo()
        self:refreshUI()
        -- if there is civ status item used, still change, to refresh civ related data
        -- if AvatarController:call("getActiveStatusByType", AvatarType_Civ) > 0 then
        --     return
        -- end
        if self.m_showType ~= 0 and CCCommonUtilsForLua:isFunOpenByKey("new_civilization_choose") then
            cc.UserDefault:getInstance():setBoolForKey("new_civilization_choose", true)
            cc.UserDefault:getInstance():flush()
        end

        GameController:call("reloadGame")
    end
end

return RaceSettingView2

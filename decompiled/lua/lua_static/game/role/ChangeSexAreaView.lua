-- @Author:chenyongda 
-- @Date: 2019-12-08
-- @Description: 更改性别和地区

local ChangeSexAreaView = class("ChangeSexAreaView", PopupBaseView)
local SettingType = {
    SettingType_Chat = 1,           --是否在聊天显示性别地区
    SettingType_Info = 2,           --是否在领主详情、排行榜等显示性别地区
}

local SexType = {
    Male = 1,
    Female = 2,
}

--需要显示的设置类型列表
local SettingConfig = {
    SettingType.SettingType_Chat,
    SettingType.SettingType_Info
}

function ChangeSexAreaView:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "Change_Sex_face")
    local view = ChangeSexAreaView.new()
    view.isPadScale = 1
    Drequire("game.role.ChangeSexAreaView_ui"):create(view, 0)
    if view:initView(data) then
    	return view
    end
end

function ChangeSexAreaView:initView(data)
    self:initData()
    self:reqData()
    self:registerTouchFuncs()

    self.ui.m_titleTxt:setString(getLang("666100"))
    self.ui.m_pTipText:setString(getLang("666101"))
    self.ui.m_pPlaceTitle:setString(getLang("666102"))
    self.ui.m_pSettingTitle:setString(getLang("666103"))

    self.ui.m_pTableView31:setTouchEnabled(false)
    for k,v in ipairs(self._areaConfig) do
        v.parentView = self
    end
    self.ui:setTableViewDataSource("m_pTableViewArea", self._areaConfig)
    return true
end

function ChangeSexAreaView:reqData()
    utils.requestServer("genderregion.show", nil, nil, function(tbl) self:getDataBack(tbl) end)
end

function ChangeSexAreaView:getDataBack(tbl)
    --性别更新
    if "0" == tbl.gender then
        self._originSex = SexType.Female
        self._curSex = SexType.Female
    elseif "1" == tbl.gender then
        self._originSex = SexType.Male
        self._curSex = SexType.Male
    else
        self._curSex = SexType.Male
    end
    self:refreshSexUI()

    --地区
    if tbl.regionId and not ("-1" == tbl.regionId) then
        self._originAreaId = tonumber(tbl.regionId)
        self._curAreaId = self._originAreaId
    else
        self._curAreaId = tonumber(self._areaConfig[1] and self._areaConfig[1].region)
    end
    self:refreshCurArea()

    --保存设置数据，刷新设置界面
    if tbl.showGenderInChat and ("-1" ~= tbl.showGenderInchat) then
        self._originSetting[SettingType.SettingType_Chat] = ("1" == tbl.showGenderInChat)
    end

    if tbl.showGender and ("-1" ~= tbl.showGender) then
        self._originSetting[SettingType.SettingType_Info] = ("1" == tbl.showGender)
    end

    if tbl.modifyGenderCD then
        self._cdTime = tonumber(tbl.modifyGenderCD)
    else
        self._cdTime = 0
    end

    if tbl.modifyGenderCost then
        self._modifyGenderCost = tbl.modifyGenderCost
    end

    local data = {}
    for k, v in ipairs(SettingConfig) do
        local isOn = true
        if false == self._originSetting[v] then
            isOn = false
        end
        data[#data + 1] = {settingType = v, isOn = isOn, parentView = self}
        self._changedSettings[v] = isOn
    end
    self.ui:setTableViewDataSource("m_pTableView31", data)
end

function ChangeSexAreaView:initData()
    self._originSetting = {}            --应用中的设置
    self._changedSettings = {}          --当前被更改的设置
    self._areaConfig = {}
    local config = CCCommonUtilsForLua:getGroupByKey("region")
    for k, v in pairs(config) do
        table.insert(self._areaConfig, v)
    end
end

function ChangeSexAreaView:setChangedSetting(settingType, isOn)
    self._changedSettings[settingType] = isOn
end

-- function ChangeSexAreaView:resetChangedSetting(settingType)
--     self._changedSettings[settingType] = nil
-- end

function ChangeSexAreaView:refreshSexUI()
    local isMale = (SexType.Male == self._curSex)
    self.ui.m_pMaleSelectSpr:setVisible(isMale)
    self.ui.m_pFemaleSelectSpr:setVisible(not isMale)

    self.ui.m_pPartical1:removeAllChildren()
    self.ui.m_pPartical2:removeAllChildren()
    self.ui.m_pPartical3:removeAllChildren()
    self.ui.m_pPartical4:removeAllChildren()
    self.ui.m_pPartical5:removeAllChildren()
    self.ui.m_pPartical6:removeAllChildren()
    if isMale then
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local plistPath = rootPath .. "skinparticle/blueman4.plist"
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_pPartical1:addChild(particle)
        end

        plistPath = rootPath .. "skinparticle/blueman5.plist"
        particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_pPartical1:addChild(particle)
        end

        plistPath = rootPath .. "skinparticle/blueman2.plist"
        particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_pPartical2:addChild(particle)
        end

        plistPath = rootPath .. "skinparticle/blueman3.plist"
        particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_pPartical2:addChild(particle)
        end

        plistPath = rootPath .. "skinparticle/blueman1.plist"
        particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_pPartical3:addChild(particle)
        end
    else
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local plistPath = rootPath .. "skinparticle/violetwoman4.plist"
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_pPartical4:addChild(particle)
        end

        plistPath = rootPath .. "skinparticle/violetwoman5.plist"
        particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_pPartical4:addChild(particle)
        end

        plistPath = rootPath .. "skinparticle/violetwoman2.plist"
        particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_pPartical5:addChild(particle)
        end

        plistPath = rootPath .. "skinparticle/violetwoman3.plist"
        particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_pPartical5:addChild(particle)
        end

        plistPath = rootPath .. "skinparticle/violetwoman1.plist"
        particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_pPartical6:addChild(particle)
        end
    end
end

function ChangeSexAreaView:refreshCurArea()
    for k, v in ipairs(self._areaConfig) do
        if tonumber(v.region) == self._curAreaId then
            self.ui.m_pCurAreaLbl:setString(getLang(v.name))
        end
    end
end

function ChangeSexAreaView:onClickMale()
    if not (SexType.Male == self._curSex) then
        if self._cdTime > 0 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("666101"))  --666101=每30天可以修改一次性别
        else
            self._curSex = SexType.Male
            self:refreshSexUI()
        end
    end
end

function ChangeSexAreaView:onClickFemale()
    if not (SexType.Female == self._curSex) then
        if self._cdTime > 0 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("666101"))  --666101=每30天可以修改一次性别
        else
            self._curSex = SexType.Female
            self:refreshSexUI()
        end
    end
end

function ChangeSexAreaView:onClickSelectArea()
    if self._cdTime > 0 then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("164934"))
    else
        self.ui.m_pAreaListNode:setVisible(not self.ui.m_pAreaListNode:isVisible())
        self.ui.m_pArrowSpr:setFlipY(self.ui.m_pAreaListNode:isVisible())
    end
end

function ChangeSexAreaView:onConfirmClick()
    if 0 == self._cdTime and self._modifyGenderCost then        --花金币弹确认弹窗
        YesNoDialog:show(getLang("666106", self._modifyGenderCost.value), function() self:onChangeConfirmed() end)
    else
        self:onChangeConfirmed()
    end
end

function ChangeSexAreaView:onChangeConfirmed()
    --改设置
    local changedSettings = {}
    for k, v in pairs(self._changedSettings) do
        local isOn = v and 1 or 0
        if v ~= self._originSetting[k] then          --设置发生改变时才发(未设置时self._originSetting[k]为nil)
            if SettingType.SettingType_Chat == k then
                table.insert(changedSettings, {"showGenderInChat", CCInteger:create(isOn)})
            elseif SettingType.SettingType_Info == k then
                table.insert(changedSettings, {"showGender", CCInteger:create(isOn)})
            end
        end
    end

    if not table.isNilOrEmpty(changedSettings) then
        utils.requestServer("genderregion.modifyPrivacy", changedSettings)
    end

    --改性别
    if self._originSex ~= self._curSex then
        local num = (self._curSex == SexType.Male) and 1 or 0
        if self._originSex then
            utils.requestServer("genderregion.modifyGender", {{"gender", CCInteger:create(num)}}, nil, function(data)
                local gender = data.infoDic.gender
                local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
                playerInfo:setProperty("gender", gender)
                CCSafeNotificationCenter:postNotification("msg_change_player_pic")
            end)
        else
            utils.requestServer("genderregion.modifyGender", {{"gender", CCInteger:create(num)}}, nil, function(data)
                CCSafeNotificationCenter:postNotification("set_sexarea_firsttime")

                local gender = data.infoDic.gender
                local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
                playerInfo:setProperty("gender", gender)
                CCSafeNotificationCenter:postNotification("msg_change_player_pic")
            end)
        end
    end

    --改地区
    if self._originAreaId ~= self._curAreaId then           --未定义地区时origin为nil
        utils.requestServer("genderregion.modifyRegion", {{"regionId", CCInteger:create(self._curAreaId)}})
    end

    PopupViewController:call("removePopupView", self)
end

function ChangeSexAreaView:tableCellTouched(tableView, cell)
    if self.ui.m_pTableViewArea == tableView then
        self._curAreaId = cell:getAreaId()
        self:refreshCurArea()
        self.ui.m_pAreaListNode:setVisible(false)
    end
end

function ChangeSexAreaView:onClickBtnClose( )
    PopupViewController:call("removePopupView", self)
end

function ChangeSexAreaView:onTouchBegan(x, y)
    return true
end

function ChangeSexAreaView:onTouchMoved(x, y)
end

function ChangeSexAreaView:onTouchEnded(x, y)
    if self.ui.m_bg and not isTouchInside(self.ui.m_bg, x, y) then
        PopupViewController:call("removePopupView", self)
        return
    end
end

return ChangeSexAreaView
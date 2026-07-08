--[[
    收藏夹界面-重做
]]

local FavoriteType = {
    ALL_TYPE = 1, -- 收藏夹-全部
    SPECIAL  = 2, -- 收藏夹-特殊
    FRIEND   = 3, -- 收藏夹-朋友
    ENEMY    = 4, -- 收藏夹-敌人
    ALLIANCE = 5, -- 联盟标记
}

local FavoriteListViewV2 = class("FavoriteListViewV2", PopupBaseView)

function FavoriteListViewV2:create()
    local view = FavoriteListViewV2.new()
    Drequire("game.WorldMapView.FavoriteListView_v2_ui"):create(view)
    if view:initView() then
        return view
    end

    return nil
end

function FavoriteListViewV2:initView()
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 4, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 9, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 101, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 504, true)

    self.ui.m_titleTxt:setString(getLang("108521"))
    self.ui.m_title_1:setString(getLang("169855")) --169855=全部
    self.ui.m_title_2:setString(getLang("149700")) --149700=特殊
    self.ui.m_title_3:setString(getLang("108506")) --108506=朋友 
    self.ui.m_title_4:setString(getLang("108520")) --108520=敌人
    self.ui.m_title_5:setString(getLang("115414")) --115414=联盟标记
    self.ui.m_checkalllabel:setString(getLang("102145")) --102145=全选

    self.m_checkall = false
    self.m_selectIndex = FavoriteType.ALL_TYPE
    FavoriteListController.getInfo()
    return true
end

function FavoriteListViewV2:onEnter()
    registerScriptObserver(self, self.getDataBack, FavoriteListController.MSG_WORLD_FAVO_GET)  -- 获取数据更新
    registerScriptObserver(self, self.onUpdateDelItem, "On_DEL_ITEM_SELECT_NOTIFY")   --点击选中删除数据通知
    registerScriptObserver(self, self.getDataBack, "msg_mark_line_al")
end

function FavoriteListViewV2:onExit()
    unregisterScriptObserver(self, FavoriteListController.MSG_WORLD_FAVO_GET)
    unregisterScriptObserver(self, "On_DEL_ITEM_SELECT_NOTIFY")
    unregisterScriptObserver(self, "msg_mark_line_al")
end

function FavoriteListViewV2:getDataBack()
    -- body
    local list = FavoriteListController.getFavoriteList()
    local rallyInfo = require("game.WorldMapView.AllianceMark.AllianceMarkController").getInstance().rallyInfo
    local group = {{},{},{},{},{}} -- [1]=全部 [2]=特殊（标记+魔镜），[3]=朋友，[4]=敌人，[5]=联盟标记
    for _, favorite in pairs(list) do
        favorite.selected = false   -- 是否选中
        favorite.tableView = self.ui.m_tableView
        table.insert(group[FavoriteType.ALL_TYPE], favorite)
        if favorite.type == 0 or favorite.type == 3 then
            table.insert(group[FavoriteType.SPECIAL], favorite)
        elseif favorite.type == 1 then
            table.insert(group[FavoriteType.FRIEND], favorite)
        elseif favorite.type == 2 then
            table.insert(group[FavoriteType.ENEMY], favorite)
        end
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local rank = allianceInfo:getProperty("rank")
    for _, mark in ipairs(rallyInfo) do
        mark.isMark = true
        mark.selected = false
        local cityInfo = WorldController:call("getCityInfoByIndex", mark.point)
        mark.name = mark.msg
        mark.canDelete = rank >= 4
        mark.tableView = self.ui.m_tableView
        table.insert(group[FavoriteType.ALLIANCE], mark)
    end

    for i = FavoriteType.ALL_TYPE, FavoriteType.ENEMY do
        table.sort(group[i], function (a, b)
            return a.createTime > b.createTime
        end)
    end

    self.groupList = group
    self:onGroupChangeImpl(self.m_selectIndex)
end

function FavoriteListViewV2:onGroupChange1()
    self:onGroupChangeImpl(FavoriteType.ALL_TYPE)
end

function FavoriteListViewV2:onGroupChange2()
    self:onGroupChangeImpl(FavoriteType.SPECIAL)
end

function FavoriteListViewV2:onGroupChange3()
    self:onGroupChangeImpl(FavoriteType.FRIEND)
end

function FavoriteListViewV2:onGroupChange4()
    self:onGroupChangeImpl(FavoriteType.ENEMY)
end

function FavoriteListViewV2:onGroupChange5()
    local playerInfo = GlobalData:call("getPlayerInfo")
    if not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyText", getLang("111138"))
        return
    end

    self:onGroupChangeImpl(FavoriteType.ALLIANCE)
end

function FavoriteListViewV2:onGroupChangeImpl(index)
    self.m_selectIndex = index

    for i = FavoriteType.ALL_TYPE, FavoriteType.ALLIANCE do
        self.ui["m_spr_clicked_"..i]:setVisible(self.m_selectIndex == i)
    end

    self.ui.m_allDelNode:setVisible(self.m_selectIndex ~= FavoriteType.ALLIANCE)
    self.ui.m_allSelNode:setVisible(self.m_selectIndex ~= FavoriteType.ALLIANCE)

    -- for i, list in ipairs(self.groupList) then
    --     for index, value in ipairs(list) do
    --         value.selected = false
    --     end
    -- end
    self:onSelectClick()
    self.ui:setTableViewDataSource("m_tableView", self.groupList[self.m_selectIndex])
end

function FavoriteListViewV2:setGroupCellSeleced(selected)
    for _, favorite in pairs(self.groupList[self.m_selectIndex]) do
        favorite.selected = selected
    end
    CCSafeNotificationCenter:call("postNotification", FavoriteListController.MSG_CHECK_BTN_CHANGE, CCBool:create(self.m_checkall))
end

-- 下方按钮
function FavoriteListViewV2:onSelectClick()
    -- 全取消
    self.ui.m_checkalllabel:setString(getLang("102145")) --102145=全选
    self.ui.m_select:setVisible(false)
    self.ui.m_unselect:setVisible(true)
    self.m_checkall = false
    self:setGroupCellSeleced(false)
    self:onUpdateDelItem()
end

function FavoriteListViewV2:onUnSelectClick()
    -- 全选中
    self.ui.m_checkalllabel:setString(getLang("101298")) --101298=取消全选
    self.ui.m_select:setVisible(true)
    self.ui.m_unselect:setVisible(false)
    self.m_checkall = true
    self:setGroupCellSeleced(true)
    self:onUpdateDelItem()
end

-- 删除收藏点
function FavoriteListViewV2:onDelOpration()
    local hasSelect = false
    for _, favorite in pairs(self.groupList[self.m_selectIndex]) do
        if favorite.selected then
            local function delCallBack()
                self:delFavorite()
            end
            YesNoDialog:call("showYesNoFun", getLang("108526"), cc.CallFunc:create(delCallBack), getLang("confirm"), nil, getLang("cancel_btn_label"))
            return
        end
    end
    if not hasSelect then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108906"))
    end
end

function FavoriteListViewV2:delFavorite()
    local p = CCArray:create()
    local d = CCArray:create()
    for _, favorite in pairs(self.groupList[self.m_selectIndex]) do
        if favorite.selected then
            p:addObject(CCInteger:create(favorite.index))
            d:addObject(CCInteger:create(favorite.serverId))
        end
    end

    FavoriteListController.delItems(p, d)
end

function FavoriteListViewV2:onUpdateDelItem()
    if self.m_selectIndex == FavoriteType.ALLIANCE then -- 联盟标记不支持批量删除
        return
    end

    local num = 0
    for _, favorite in pairs(self.groupList[self.m_selectIndex]) do
        if favorite.selected then
            num = num + 1
        end
    end

    -- dump(self.groupList[self.m_selectIndex], "------ FavoriteListViewV2:getDataBack groupList", 10)
    if num == 0 then
        self.ui.m_select:setVisible(false)
        self.ui.m_unselect:setVisible(true)
        self.ui.m_checkalllabel:setString(getLang("102145")) --102145=全选
    end

    self.ui.m_delNum:setString("(".. tostring(num)..")")
end

function FavoriteListViewV2:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return FavoriteListViewV2


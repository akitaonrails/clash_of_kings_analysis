---
--- Created by pengzhou.
--- DateTime: 2018/4/25 下午8:45
---

local AllServerRankDetailView = class("AllServerRankDetailView",
function()
    return PopupBaseView:create()
end)

function AllServerRankDetailView:create(info)
    local view = AllServerRankDetailView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "AllServerRank_face")
    Drequire("game.activity.AllServerRank.AllServerRankDetailView_ui"):create(view, 0)
    if view:initView(info) == false then
        return nil
    end
    return view
end

--"@@ AllServerRankDetailView" = {
--    "id"       = "30048120"
--    "location" = "2"
--    "rankType" = 0
--    "title"    = "4511027"
--    "type"     = "11"
--}

function AllServerRankDetailView:initView(info)

    self.m_info = info
    self.myRank = 0
    self.totalPlayerInRankView = 0

    self:initNodeEvent()
    self:initTouchLayer()

    -- self.ui.m_titleLabel:setString(getLang(info.title))
    self.ui.m_titleLabel:setString(info.title)

    self.ui.m_tNameLabel:setString(getLang("171031")) -- 171031=名字
    self.ui.m_tPowerLabel:setString(getLang("4511035")) -- 4511035=分数
    self.ui.m_tServerLabel:setString(getLang("4511036")) -- 4511036=服务器·联盟
    self.ui.m_myRankLabel:setString("")


    self:initParticel()
    self:getRankData()

    self.ui.m_hideButton:setVisible(false)

    return true
end


function AllServerRankDetailView:initParticel()
    local resName = "wangguan_1"
    local particle = ParticleController:call("createParticle", resName)
    particle:setPosition(cc.p(80,50))
    self.ui.m_pWangGuan:addChild(particle)

    resName = "wangguan_2"
    particle = ParticleController:call("createParticle", resName)
    particle:setPosition(cc.p(31,32))
    self.ui.m_pWangGuan2:addChild(particle)

    resName = "wangguan_3"
    particle = ParticleController:call("createParticle", resName)
    particle:setPosition(cc.p(31,32))
    self.ui.m_pWangGuan3:addChild(particle)
end

function AllServerRankDetailView:getRankData()

    GameController:call("getInstance"):call("showWaitInterface")
    local cmd = Drequire("game.activity.AllServerRank.AllServerRankDetailOpenCmd"):create(self.m_info.rankType,
    function (tbl) -- success
        self:rankDataSuccess(tbl)
    end,
    function() -- fail
        self:rankDataFail()
    end )
    cmd:sendAndRelease()

    -- 测试
    --local tbl = {}
    --tbl.rankMap = {}
    --
    --for i = 1, 10 do
    --    local a = {
    --        allianceName = "kkyt",
    --        armyKill = "1257152262",
    --        rank = tostring(i),
    --        serverId = "520",
    --        uid = "594779310000707",
    --        val = "1257152262",
    --        pic = "0",
    --        name = "pp11"
    --    }
    --
    --    table.insert(tbl.rankMap, a)
    --end
    --
    --self:rankDataSuccess(tbl)

end


--"@@ getRankData" = {
--    "_cok_"      = "714916000122"
--    "addingTime" = "1524715066"
--    "infoDic" = {
--        "rankType" = 0
--    }
--    "rankMap" = {
--        1 = {
--            "allianceName" = ""
--            "armyKill"     = "1257152262"
--            "rank"         = "1"
--            "serverId"     = "520"
--            "uid"          = "8190786000373"
--            "val"          = "1257152262"
--        }
--        2 = {
--            "allianceName" = "kkyt"
--            "armyKill"     = "839240170"
--            "rank"         = "2"
--            "serverId"     = "520"
--            "uid"          = "1602231410000636"
--            "val"          = "839240170"
--        }

function AllServerRankDetailView:rankDataSuccess(tbl)
    GameController:call("getInstance"):call("removeWaitInterface")
    self.myRank = 0
    self.totalPlayerInRankView = 0
    if not tbl.rankMap then
        LuaController:flyHint("", "", getLang("138130"))  -- 138130=暂无记录
        return
    end

    if CCCommonUtilsForLua:isFunOpenByKey("k_star_show_switch") then
        if tbl.hideStatus then
            self.ui.m_hideButton:setVisible(true)
            self.ui.m_hideButton:setEnabled(true)
            if tbl.hideStatus == "1" then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_hideButton, getLang("140473")) -- 140473=领主ID已隐藏
            else
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_hideButton, getLang("140478")) -- 140478=隐藏领主姓名
            end
        else
            self.ui.m_hideButton:setVisible(false)
        end
    end

    local rankMap = tbl.rankMap


    -- 计算我的排名
    self.ui.m_myRankLabel:setString(getLang("169098")) -- 169098=未上榜

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local uid = playerInfo:getProperty("uid")
    for i, v in ipairs(rankMap) do
        if v.uid == uid then
            self.myRank = i
            self.ui.m_myRankLabel:setString(getLang("170902") .. i) -- 170902=我的排名：
            break
        end
    end

    -- 前三名初始化
    local len = 3
    if #tbl.rankMap < 3 then
        len = #tbl.rankMap
    end

    for i = 1, 3 do
        self.ui["m_nameLabel" .. i]:setString("")
        self.ui["m_powerLabel" .. i]:setString("")
        self.ui["m_serverLabel" .. i]:setString("")
    end

    self._frontData = {}
    for i = 1, len do
        table.insert(self._frontData, tbl.rankMap[i])

        -- 玩家是否隐藏名字
        if tbl.rankMap[i].hideKing == "1" then
            self.ui["m_nameLabel" .. i]:setString(getLang("140473")) --  140473=领主ID已隐藏
        else
            self.ui["m_nameLabel" .. i]:setString(tbl.rankMap[i].name)
        end

        self.ui["m_powerLabel" .. i]:setString(CC_CMDITOA(tbl.rankMap[i].val))

        local str = nil
        if tbl.rankMap[i].hideKing == "1" then  -- 玩家是否隐藏联盟

        else
            if tbl.rankMap[i].serverId and tbl.rankMap[i].serverId ~= "" then
                str = tbl.rankMap[i].serverId
            end

            if tbl.rankMap[i].allianceShortName and tbl.rankMap[i].allianceShortName ~= ""  then
                if str and str ~= "" then
                    str = str .. "·" .. tbl.rankMap[i].allianceShortName
                else
                    str = tbl.rankMap[i].allianceShortName
                end
            end
        end

        if str then
            self.ui["m_serverLabel" .. i]:setString(str)
        end

        self.ui["m_headNode" .. i]:removeAllChildren()

        local pic = tbl.rankMap[i].pic
        if not pic or pic == "0" then
            pic = "g044.png"
        else
            pic = pic .. ".png"
        end


        -- local head = CCLoadSprite:call("createSprite", pic)
        -- head:setScale(0.5)
        local picfraId = ""
        if tbl.rankMap[i].picfraId and tbl.rankMap[i].picfraId ~= "" then 
            picfraId = tbl.rankMap[i].picfraId
        end

        local head = CCCommonUtilsForLua:call("makeUserHeadIcon",tbl.rankMap[i].uid, pic, picfraId, 0, 55)
        self.ui["m_headNode" .. i]:addChild(head)
    end


    if #rankMap > 3 then
        for i = 1, 3 do
            table.remove(rankMap,1)
        end
        self.totalPlayerInRankView = #tbl.rankMap
        self.ui:setTableViewDataSource("m_listTableView", tbl.rankMap)
        self.curContentOffset = self.ui.m_listTableView:getContentOffset()
    else
        self.ui:setTableViewDataSource("m_listTableView", {})
    end


end

function AllServerRankDetailView:rankDataFail()
    GameController:call("getInstance"):call("removeWaitInterface")
end

function AllServerRankDetailView:onHelpButtonClick(pSender, event)
    -- 4510022=排行榜每小时刷新，仅支持在角色所属服务器刷新数据；本期榜单数据每次最强王国采集阶段之前清空并重新排名
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("4510022") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function AllServerRankDetailView:onHideButtonClick(pSender, event)

    --Dprint("@@ onHideButtonClick")
    GameController:call("getInstance"):call("showWaitInterface")
    local cmd = Drequire("game.activity.AllServerRank.AllServerRankHideNameCmd"):create(self.m_info.location,
    function (tbl) -- success
        GameController:call("getInstance"):call("removeWaitInterface")
        --Dprint("@@ onHideButtonClick 1")
        if tbl.hideStatus then
            self.ui.m_hideButton:setVisible(true)
            self.ui.m_hideButton:setEnabled(true)
            if tbl.hideStatus == "1" then
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_hideButton, getLang("140473")) -- 140473=领主ID已隐藏
            else
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_hideButton, getLang("140478")) -- 140478=隐藏领主姓名
            end
        end
        LuaController:flyHint("", "", getLang("4511037"))  -- 4511037=隐藏领主姓名功能 每小时刷新榜单时生效

    end,
    function(tbl) -- fail
        --Dprint("@@ onHideButtonClick 2")
        GameController:call("getInstance"):call("removeWaitInterface")
    end )
    cmd:sendAndRelease()
end

function AllServerRankDetailView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function AllServerRankDetailView:onEnter()
    UIComponent:call("getInstance"):call("showPopupView", 1)
end

function AllServerRankDetailView:onExit()

end


function AllServerRankDetailView:initTouchLayer()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end


function AllServerRankDetailView:onTouchBegan(x, y)
    self.touchType = nil
    if touchInside(self.ui.m_myRankLabel, x, y) then
        self.touchType = 1
        return true
    end
    return false
end

function AllServerRankDetailView:onTouchMoved(x, y)

end

function AllServerRankDetailView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_myRankLabel, x, y) then
        if self.myRank > 4 and self.totalPlayerInRankView > 2 and self.curContentOffset then
            local viewSize = self.ui.m_listTableView:getContentSize()
            local y = self.curContentOffset.y + (self.myRank-4)*92
            self.ui.m_listTableView:setContentOffset(CCPoint(0, y))
        end
    end
end

function AllServerRankDetailView:onClickPicBtn1(pSender, event)
    self:picClick(1)
end

function AllServerRankDetailView:onClickPicBtn2(pSender, event)
    self:picClick(2)
end

function AllServerRankDetailView:onClickPicBtn3(pSender, event)
    self:picClick(3)
end

function AllServerRankDetailView:picClick(idx)

    if self._frontData[idx] then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("GeneralsPopupView"), "name")
        dict:setObject(CCString:create(self._frontData[idx].uid), "uid")
        LuaController:call("openPopViewInLua", dict)
    end

end

return AllServerRankDetailView
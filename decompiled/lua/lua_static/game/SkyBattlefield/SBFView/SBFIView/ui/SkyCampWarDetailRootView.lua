--阵营战争详情
--暂时屏蔽士气集结

local R = tostring
local FactionMassWarHeadCell = Drequire("game.NewWorld.FactionMassWarHeadCell")
local SkyCampWarDetailRootView =
    class(
    "SkyCampWarDetailRootView",
    function()
        return PopupBaseView:create()
    end
)
local SkyCampWarDetailCell = class(" SkyCampWarDetailCell", cc.Layer) --
--部队的详情Cell 通用的CCBI 如果新增东西 注意ccbi差距

local SkyCampWarDetailDragonCell = class("SkyCampWarDetailDragonCell", cc.Node)
local SkyCampWarDetailGeneralsCell = class("SkyCampWarDetailGeneralsCell", cc.Node)
local SkyCampWarDetailSoldierCell = class("SkyCampWarDetailSoldierCell", cc.Node)

local ccud = cc.UserDefault:getInstance()

local SkyBattlefieldController =
    require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

local AllianceTeamInfoLua = Drequire("game.NewWorld.AllianceTeamInfoLua")
local YuanJunInfoLua = Drequire("game.NewWorld.YuanJunInfoLua")

function SkyCampWarDetailRootView:create(data)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 250, true)
    CCLoadSprite:call("doResourceByCommonIndex", 504, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_MONSTERLAYERLITTLE)
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build1_face")

    local view = SkyCampWarDetailRootView.new()
    Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyCampWarDetailRootView_ui"):create(view, 0)
    if view:initView(data) == false then
        return nil
    end
    return view
end

function SkyCampWarDetailRootView:initView(data)
    self.teamId = data.teamId
    self.m_data = data
    self.campWarCtl = require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()

    -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_jieSanBtn, getLang("115191"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_attackBtn, getLang("115193"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_supportBtn, getLang("115151"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goHomeBtn, getLang("115157"))

    self.listSize = self.ui.m_infoList:getContentSize()
    --CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_infoList, NODEPOS_X.CENTER)
    self:updateWarInfo(data.teamDetail)
    return true
end

function SkyCampWarDetailRootView:updateWarInfo(teamDetail)
    self.campBattleTeam = teamDetail.campBattleTeam

    self.m_info = AllianceTeamInfoLua.new(teamDetail.campBattleTeam)
    self.myUid = PlayerInfoController:getUid()

    if self.m_info then
        if self:isMoveTag() then
            -- self:closeSchedule()
            self.m_tagMarchData = SBFMController.getInstance():getMarchInfo(self.m_info.m_caravanUuid)
        --  self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        end

        self:updateListSize() --滑动区域适配
        self.ui.m_moraleNode:setVisible(false)
        self.teamBattleType = self.m_info.m_targetType --目标点类型

        self.m_isAttackBoss = (self.m_info.m_targetType == WorldCityType.ActBossTile) --是否为boss

        self:updateData()

        self:updateTargetIcon()

        self:setBattleTittle()

        if self:isMoveTag() then
            local point = self:getMoveTagPos()
            local pos = string.format("(X:%d,Y:%d)", point.x, point.y)
            self.ui.m_targetPosTxt:setString(pos)
        else
            local point = WorldController:call("getPointByIndex", tonumber(self.m_info.m_targetId))
            local pos = string.format("(X:%d,Y:%d)", point.x, point.y)
            self.ui.m_targetPosTxt:setString(pos)
        end

        self:upateTeamInfo()

        self:updateProgress()

        self:initWarTableView()
    end
end

function SkyCampWarDetailRootView:getMoveTagPos()
    if self.m_tagMarchData then
        local x, y = self.m_tagMarchData:getLocation()

        if x and y then
            local point = WorldController:call("getTilePointByViewPoint", ccp(x, y))
            return point
        end
    end
    return ccp(-1, -1)
end
function SkyCampWarDetailRootView:setBattleTittle() --
    local leader = getLang("115222")
    local posInfo = ""
    local leaderName = ""
    local battleText = self.campBattleTeam.is == "1" and "163000" or "108582"
    self.ui.m_teamTitle:setString(getLang("115223"))
    self.ui.m_battleTxt:setString(getLang(battleText))
    self.ui.m_svipHelpBtn:setVisible(false)
    if self.m_info.m_mySide == 1 then
        local textColor = cc.c3b(255, 35, 35)
        self.ui.m_statusTxt:setColor(textColor)
        self.ui.m_txtNum1:setColor(textColor)
        self.ui.m_battleTxt:setColor(textColor)
        self.ui.m_moraleTxt:setColor(textColor)
        -- if self.campBattleTeam.attackAAbbr ~= "" then
        --     leader = "("..self.campBattleTeam.attackAAbbr..")"
        -- end
        leader = leader .. self.m_info.m_attackName
        leaderName = self.m_info.m_attackUid
        self.ui.m_attNode:setVisible(true)
        self.ui.m_defNode:setVisible(false)
    else
        local textColor = cc.c3b(61, 164, 198)
        self.ui.m_statusTxt:setColor(textColor)
        self.ui.m_txtNum1:setColor(textColor)
        self.ui.m_battleTxt:setColor(textColor)
        self.ui.m_moraleTxt:setColor(textColor)

        -- if self.campBattleTeam.attackAAbbr ~= "" then
        --     leader = "("..self.campBattleTeam.attackAAbbr..")"
        -- end
        leader = leader .. self.m_info.m_targetName
        leaderName = self.m_info.m_targetUid
    end
    if leaderName == "" then
        leader = getLang("115222") .. (self.campBattleTeam.teamType == "3" and getLang("360434") or getLang("360433"))
    end
    self.ui.m_leaderTxt:setString(leader)
end
function SkyCampWarDetailRootView:updateTargetIcon() --刷新目标形象
    self.ui.m_cityIconNode:removeAllChildren()
    local cityClipper = CCClipNode:call("create", 136, 136)
    cityClipper:setPosition(ccp(-136 / 2, -136 / 2))
    self.ui.m_cityIconNode:addChild(cityClipper)

    local cityNode = CCNode:create()
    cityNode:setScale(0.8)
    cityClipper:addChild(cityNode)

    if self.m_isAttackBoss then --如果是boss
        local monsterName =
            CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.m_info.m_monsterId, "name")
        local monsterInfo = WorldController:call("getMonsterInfoById", self.m_info.m_monsterId)

        if nil ~= monsterInfo then
            local frame = monsterInfo:call("getBustFrame")
            if nil ~= frame then
                local spr = cc.Sprite:createWithSpriteFrame(frame)
                spr:setScale(0.4)
                spr:setPosition(ccp(78, 58))
                CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 230, true)
                cityNode:addChild(spr)
            end
        end

        self.ui.m_teamTargetTxt:setString(getLang(monsterName))
    else
        if tonumber(self.m_info.m_targetType) == WorldCityType.CityTile then
            local spr = self:createTargetPic(self.m_info)
            spr:setPosition(ccp(68, 68))
            cityNode:addChild(spr)
            self.ui.m_teamTargetTxt:setString(self.m_info.m_targetName)
        else
            local picName = self:getCityTargerPicAndName()
            local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(picName)
            local spr = cc.Sprite:createWithSpriteFrame(frame)
            spr:setScale(0.4)
            spr:setPosition(ccp(68, 68))
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 230, true)
            cityNode:addChild(spr)
            self.ui.m_teamTargetTxt:setString(self.m_info.m_targetName)
        end
    end
end

function SkyCampWarDetailRootView:createTargetPic(massInfo)
    local iconStr = massInfo.m_targetPic
    local uid = massInfo.m_targetUid
    local picVer = massInfo.m_targetPicVer
    if iconStr == "" or iconStr == "0" then
        iconStr = "g044"
    end
    -- iconStr.append(".png");
    local pic = CCLoadSprite:createSprite(iconStr .. ".png", CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    CCCommonUtilsForLua:setSpriteMaxSize(pic, 94)

    return pic
end

function SkyCampWarDetailRootView:getCityTargerPicAndName()
    local picName = ""
    local scale = 1

    if self:isMoveTag() then
        picName = "ICON_ranking_bdzl"
    else
        picName =
            SkyBattlefieldController:getbuildPicName(
            tonumber(self.m_info.m_targetType),
            self.campBattleTeam.option_build_id
        )
        if picName == "" then
            picName = "ICON_ranking_bdzl"
        end
    end
    return picName .. ".png"
    -- local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(pic..".png")
end

function SkyCampWarDetailRootView:updateListSize() --滑动区域适配
    self.ui.m_infoList:setContentSize(self.listSize)
    local dh = 0
    if self.m_info.m_attackUid == self.myUid then
        self.ui.m_bottomNode:setVisible(self.m_info.m_battleType == 2)
        dh = dh + ((self.m_info.m_battleType == 2) and 0 or 82)
    elseif self.m_info.m_battleType == 2 then
        dh = dh + 82
        self.ui.m_bottomNode:setVisible(false)
    elseif self.m_info.m_targetId == self.myUid then
        dh = dh + 82
        self.ui.m_bottomNode:setVisible(false)
    else
        self.m_bottomNode:setVisible(true)
    end

    local size = self.ui.m_infoList:getContentSize()
    self.ui.m_infoList:setContentSize(
        cc.size(self.ui.m_infoList:getContentSize().width, self.ui.m_infoList:getContentSize().height + dh)
    )
end
--刷线队列详情数据
function SkyCampWarDetailRootView:updateData()
    self.m_members = self.m_info.m_member
    self.m_reinforce = {}
    self.m_listData = {}
    self.m_isAttackPer = (self.m_info.m_battleType == 0 or self.m_info.m_battleType == 2)

    local myUid = ""
    for index = 1, #self.m_info.m_member do
        local data = self.m_info.m_member[index]
        data.type = 1

        self.m_listData[#self.m_listData + 1] = data

        if data.m_uid == self.myUid then
            myUid = self.myUid
        end
    end

    local tmpNum = 100 - #self.m_listData

    tmpNum = math.max(tmpNum, 0)
    for index = 1, tmpNum do
        local data = {}
        data.type = 2
        data.m_open = false
        data.m_teamId = self.m_info.m_teamId
        data.m_teamSoldier = self.m_info.m_maxSoldiers - self.m_info.m_currSoldiers
        data.m_arrivalTime = self.m_info.m_waitTime
        data.uid = self.m_info.m_attackId
        data.m_uid = myUid
        data.m_isLeader = false
        data.m_canUse = true
        data.m_index = 2
        data.m_num = self.m_info.m_attackId

        self.m_listData[#self.m_listData + 1] = data
    end

    for index = 1, #(self.m_info.m_reinforce or {}) do
        local data = self.m_info.m_member[index]
        self.m_reinforce[#self.m_reinforce + 1] = data
    end
end
function SkyCampWarDetailRootView:upateTeamInfo()
    if self.m_info.m_battleType == 2 then
        local useNumn = 0
        local current = 0
        local waitTime = self.m_info.m_waitTime
        local now = GlobalData:call("getWorldTime")
        for index = 1, #(self.m_info.m_member) do
            local data = self.m_info.m_member[index]
            local arrivalTime = data.m_arrivalTime
            if waitTime <= 0 and (arrivalTime - now) > 0 and (not data.m_isLeader) then
            else
                useNumn = useNumn + 1
            end
            current = current + tonumber(data.m_num)
        end

        local nowTime = GlobalData:call("getWorldTime")
        local haveTime = waitTime - nowTime

        self.ui.m_txtNum1:setString(useNumn)
        -- self.ui.m_jieSanBtn:setVisible(true)
        -- self.ui.m_jieSanBtn:setEnabled(haveTime > 0)

        local armStr = getLang(108557)
        armStr = armStr .. ":" .. current .. "/" .. self.m_info.m_maxSoldiers
        self.ui.m_armyNum:setString(armStr)
    else
        self.ui.m_txtNum1:setString(#self.m_reinforce + 1)
        self.ui.m_moraleTxt:setVisible(false)

        self.ui.m_supportBtn:setVisible(false)
        local haveSelf = false
        for index = 1, #(self.m_info.m_member) do
            local data = self.m_info.m_member[index]
            if data.uid == self.myUid then
                haveSelf = true
                break
            end
        end

        self.ui.m_goHomeBtn:setVisible(haveSelf and self.m_info.m_targetUid ~= self.myUid)

        local armStr = getLang(108557)
        armStr = armStr .. ":" .. (self.m_info.m_reinfoceCount or 0) .. "/" .. (self.m_info.m_reinforceMax or 0)
        self.ui.m_armyNum:setString(armStr)
    end
end

function SkyCampWarDetailRootView:updateProgress()
    if not self.m_info.m_waitTime or not self.m_info.m_marchTime then
        return
    end
    local nowTime = GlobalData:call("getWorldTime")
    local haveTime = self.m_info.m_waitTime
    local march = self.m_info.m_marchTime - GlobalData:call("getWorldTime")
    self.m_clipper = CCClipNode:call("create", 350, 16)
    self.m_clipper:setPosition(ccp(0, 0))
    self.ui.m_clipperNode:addChild(self.m_clipper)
    local flagIcon = (self.m_info.m_mySide == 1) and "PRO_hongse.png" or "PRO_lanse.png"
    local img = CCLoadSprite:call("createScale9Sprite", flagIcon)
    img:setAnchorPoint(anchorPoint)
    img:setContentSize(cc.size(350, 16))
    if haveTime > 0 or march > 0 then
        self:closeSchedule()
        self.v_scheduleId =
            self:getScheduler():scheduleScriptFunc(
            function(dt)
                self:updateTime(dt)
            end,
            1,
            false
        )
    end
end

function SkyCampWarDetailRootView:isMoveTag()
    return self.m_info.m_targetId == 0
end

function SkyCampWarDetailRootView:updateTime(dt)
    local nowTime = GlobalData:call("getWorldTime")
    local haveTime = self.m_info.m_waitTime - nowTime
    local march = self.m_info.m_marchTime - nowTime
    local len = 0
    local totalTime = 0
    self.m_refreshMarch = not (haveTime == 0)
    -- self.ui.m_jieSanBtn:setEnabled(haveTime > 0)

    if haveTime > 0 then
        totalTime = self.m_info.m_waitTime - self.m_info.m_createTime
        len = haveTime / totalTime
        len = math.max(len, 0)
        len = math.min(len, 1)

        self.m_clipper:setContentSize(cc.size((1 - len) * 350, 16))
        self.ui.m_statusTxt:setString(getLang("115130", CC_SECTOA(math.ceil(haveTime))))
    elseif march > 0 then
        totalTime = self.m_info.m_marchTime - self.m_info.m_waitTime
        len = haveTime / totalTime
        len = math.max(len, 0)
        len = math.min(len, 1)

        self.m_clipper:setContentSize(cc.size((1 - len) * 350, 16))
        self.ui.m_statusTxt:setString(getLang("115131", CC_SECTOA(math.ceil(march))))
    else
        self.ui.m_statusTxt:setString("00:00:00")
        -- self.m_clipper:setContentSize(cc.size(350,16))
        self:closeSchedule()
        -- self:call("closeSelf")
        return
    end

    if self:isMoveTag() then
        local point = self:getMoveTagPos()
        local pos = string.format("(X:%d,Y:%d)", point.x, point.y)
        self.ui.m_targetPosTxt:setString(pos)
    end

    if not m_refreshMarch and haveTime <= 0 then --刷新一手
        local useNumn = 0
        local current = 0
        local waitTime = self.m_info.m_waitTime
        local now = GlobalData:call("getWorldTime")
        for index = 1, #(self.m_info.m_member) do
            local data = self.m_info.m_member[index]
            local arrivalTime = data.m_arrivalTime
            if (arrivalTime - now) > 0 and (not data.m_isLeader) then
            else
                useNumn = useNumn + 1
            end
            current = current + tonumber(data.m_num)
        end
        self.ui.m_txtNum1:setString(useNumn)

        local armStr = getLang(108557)
        armStr = armStr .. ":" .. current .. "/" .. self.m_info.m_maxSoldiers

        self.ui.m_armyNum:setString(armStr)

    -- self.m_tableView:reloadData()
    end
end

function SkyCampWarDetailRootView:closeSchedule()
    -- body
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
end
function SkyCampWarDetailRootView:initWarTableView()
    if not self.m_tableView then
        self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(
            function(tab, idx)
                return self:cellSizeForTable(tab, idx)
            end,
            cc.TABLECELL_SIZE_FOR_INDEX
        )
        self.m_tableView:registerScriptHandler(
            function(tab, idx)
                return self:tableCellAtIndex(tab, idx)
            end,
            cc.TABLECELL_SIZE_AT_INDEX
        )
        self.m_tableView:registerScriptHandler(
            function(tab)
                return self:numberOfCellsInTableView(tab)
            end,
            cc.NUMBER_OF_CELLS_IN_TABLEVIEW
        )
        self.ui.m_infoList:addChild(self.m_tableView)
    end
    self.m_tableView:reloadData()
end

function SkyCampWarDetailRootView:tableCellAtIndex(tabView, idx)
    if (idx >= #self.m_listData) then
        return
    end

    local luaIndex = idx + 1
    local warInfo = self.m_listData[luaIndex]
    local cell = tabView:dequeueCell()
    if not cell then
        cell = SkyCampWarDetailCell:create() --默认为0
        local function setSelect(uuid)
            -- body

            for k, v in pairs(self.m_listData) do
                -- body
                if v.type ~= 2 and uuid == v.m_uuid then
                    v.m_open = not v.m_open
                    break
                end
            end

            local cur = self.m_tableView:getContentOffset()
            local max = self.m_tableView:maxContainerOffset()
            local min = self.m_tableView:minContainerOffset()

            self.m_tableView:reloadData()
            local minNow = self.m_tableView:minContainerOffset()
            cur.y = cur.y + minNow.y - min.y
            self.m_tableView:setContentOffset(cur)
        end
        cell:setSelectFun(setSelect)
    end

    cell:updateView(warInfo, self.m_info)
    return cell
end

function SkyCampWarDetailRootView:numberOfCellsInTableView(tabView)
    return #self.m_listData
end

function SkyCampWarDetailRootView:cellSizeForTable(tabView, idx)
    local luaIndex = idx + 1
    if luaIndex > #self.m_info.m_member then
        return 640, 120
    end

    local data = self.m_listData[luaIndex]
    if data.m_open and data.type ~= 2 then
        local num = #data.m_soldiers

        if data.m_dragon then
            num = num + 1
        end

        if data.m_NewGenerals then
            num = num + 1
        end

        local row = num / 2 + (num % 2 == 0 and 0 or 1)
        local addH = row * 100 + 20

        -- if data.m_uid ~= self.myUid and  (not data.m_isLeader) and  self.m_info.m_battleType == 2 then
        --     return 640, 120+addH+120
        -- end

        return 640, 120 + addH + 60
    end
    return 640, 120
end

function SkyCampWarDetailRootView:cancel()
    PopupViewController:call("removeAllPopupView")
end

function SkyCampWarDetailRootView:onReturn(tbl)
    if tbl.infoDic.uuid == "" then
        return
    end
    for k, v in ipairs(self.m_info.m_member) do
        if v.m_uuid == tbl.infoDic.uuid then
            table.remove(self.m_info.m_member, k)
            break
        end
    end
    self:updateData()
    self:upateTeamInfo()
    self.m_tableView:reloadData()
end
function SkyCampWarDetailRootView:onEnter()
    self:setTitleName(getLang("115138"))

    gNotifierCenter:listen("update_skyCampWar_cancel", self.cancel, self)
    gNotifierCenter:listen("update_skyCampWar_return", self.onReturn, self)
    self:updateProgress()
end

function SkyCampWarDetailRootView:onExit()
    -- gNotifierCenter:ignore("update_skyCampWarDetail_info", self.updateWarInfo, self)
    gNotifierCenter:ignore("update_skyCampWar_cancel", self.cancel, self)
    gNotifierCenter:ignore("update_skyCampWar_return", self.onReturn, self)
    self:closeSchedule()
    self:stopAllActions()
end

function SkyCampWarDetailRootView:onGoToWorld()
    local pos = nil
    if self:isMoveTag() then
        pos = self:getMoveTagPos()
    else
        pos = WorldController:call("getPointByIndex", tonumber(self.m_info.m_targetId))
    end

    if pos and pos.x ~= -1 and pos.y ~= -1 then
        PopupViewController:call("forceClearAll", true)
        if SceneController:call("getCurrentSceneId") == 11 then
            local point = WorldController:call("getPointByIndex", tonumber(pos))
            WorldMapView:call("gotoTilePoint", pos)
        else
            if not self:isMoveTag() then
                SceneController:call("gotoScene", 11, false, true, tonumber(self.m_info.m_targetId))
            end
        end
    end
    --    if pos and pos.x~= -1 and  pos.y~= -1 then
    --     PopupViewController:call("forceClearAll", true)
    --    -- local point = WorldController:call("getInstance"):call("getIndexByPoint", pos)
    --     WorldMapView:call("gotoTilePoint", pos)
    --    end
end

function SkyCampWarDetailRootView:jieSanAlliacne()
    if self.teamBattleType == WorldCityType.ActBossTile or self.teamBattleType == WorldCityType.AllianceBoss then
        -- 确认
        local function confirmFunc()
            self.campWarCtl:reqSkyCampWarCancel(self.m_info.m_teamId, self:isMoveTag())
        end

        local dialog = YesNoDialog:call("show", getLang("137458"), cc.CallFunc:create(confirmFunc))

        if
            self.teamBattleType == WorldCityType.ActBossTile and
                CCCommonUtilsForLua:isFunOpenByKey("Chief_monster_assembly")
         then
            local usePower = CCCommonUtilsForLua:getPropById(self.m_info.m_monsterId, "usePower")
            local power =
                usePower ~= "" and usepowerStr or
                GlobalData:call("shared"):getProperty("worldConfig"):getProperty("boss_decr")
            dialog:call("setTimeLabel", getLang("661003", power))
        else
            dialog:call("setTimeLabel", getLang("180237"))
        end
    else
        self.campWarCtl:reqSkyCampWarCancel(self.m_info.m_teamId, self:isMoveTag())
    end
end

----------------------------------SkyCampWarDetailCell--------------------------
function SkyCampWarDetailCell:create(params)
    local view = SkyCampWarDetailCell.new()
    utils.getExtendClass("Template_ui"):create(
        view,
        "SkyCampWarDetailCell.ccbi",
        0,
        nil,
        true,
        {"onSpeedClick", "onGoHomeClick"}
    )
    if view:initView() then
        return view
    end
end

function SkyCampWarDetailCell:initView()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_speedBtn, getLang("108558"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_goHomeBtn, getLang("115192"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_daJieBtn, getLang("115191"))

    self.myUid = PlayerInfoController:getUid()

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    return true
end

function SkyCampWarDetailCell:setSelectFun(fun)
    self.setSelectDelegate = fun
end

function SkyCampWarDetailCell:onTouchBegan(x, y)
    if (isTouchInside(self.ui.m_clickArea, x, y)) then
        self.m_touchPoint = ccp(x, y)
        return true
    end

    return false
end

function SkyCampWarDetailCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then
        return
    end

    if self.m_data.type == 2 then
        Dprint("")
        if self.m_data.m_index == 2 then
            local haveTime = self.m_data.m_arrivalTime - GlobalData:call("getWorldTime")
            if (self.m_data.m_uid == self.myUid) then --115214=在同一個隊伍中只能派遣一支部隊
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("115214"))
            elseif not self.m_data.m_canUse then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("115214"))
            elseif haveTime > 0 then
                local function doScout()
                    local current = WorldController:call("getCurrentMarchCount")
                    local max = WorldController:call("getMaxMarchCount")

                    if current >= max then
                        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52585089"))
                        return
                    end

                    local nums = SkyBattlefieldController.atkBossNum
                    if nums <= 0 and self.m_isAttackBoss then
                        CCCommonUtilsForLua:call("flyText", getLang("169948"))
                        return
                    end

                    if self.m_team_data.m_isSkyCaravan == 1 then
                        local marchInfo = SBFMController.getInstance():getMarchInfo(self.m_team_data.m_caravanUuid)

                        if not marchInfo then
                            CCCommonUtilsForLua:call("flyHint", "", "", getLang("53110055"))
                            return
                        end
                        -- 发起集结，部队到目标点集合的时间
                        local myPosition = WorldController:call("getIndexByPoint", WorldController:call("getInstance"):getProperty("selfPoint"))
                        local targetPoint = self.m_team_data.m_attackId
                        local assembleData = {}
                        assembleData.isTeam = 1
                        assembleData.teamId = self.m_team_data.m_teamId
                        assembleData.startIndex = myPosition
                        assembleData.targetIndex = targetPoint
                        local view =
                            Drequire("game.CommonPopup.BattleView"):createViewForSkyMineEscort(
                            -172,
                            marchInfo.uuid,
                            "SBFM_COMMERCIAL_ASSIST",
                            self.m_data.m_teamSoldier,
                            assembleData
                        )
                        PopupViewController:addPopupInView(view)
                        -- SBFMController.getInstance():getMarchTime(marchInfo.uuid) --加入集结的时间 这里需要加参数
                    else
                        WorldController:call(
                            "openMarchDeploy",
                            self.m_data.m_num,
                            1,
                            self.m_data.m_teamSoldier,
                            69,
                            -1,
                            self.m_data.m_teamId,
                            self.m_team_data.teamBattleType,
                            1.0,
                            0,
                            false,
                            0,
                            0,
                            self.m_team_data.m_isDiy and 2 or 0,
                            -1,
                            false,
                            self.m_data.m_arrivalTime
                        )
                    end
                end

                local warningTips = ToolController:call("getBeforeBattleWarning")
                if warningTips ~= "" and (not self.m_isAttackBoss) then
                    YesNoDialog:call("show", warningTips, cc.CallFunc:create(doScout))
                else
                    doScout()
                end
            end
        end
    else
        if self.setSelectDelegate then
            self.setSelectDelegate(self.m_data.m_uuid)
        end
    end
end

function SkyCampWarDetailCell:updateView(data, team)
    self.m_data = data
    self.m_team_data = team

    self.m_isAttackBoss = (self.m_team_data.m_targetType == WorldCityType.ActBossTile)

    --我自己是不是车头
    self.isLeader = (self.m_team_data.m_attackUid == self.myUid)

    self.ui.m_unUseNode:setVisible(false)
    self.ui.m_moveNode:setVisible(false)
    self.ui.m_scienceNode:setVisible(false)
    self.ui.m_soldierNode:removeAllChildren()
    self.ui.m_funNode:setVisible(false)
    self.ui.m_moveNode:setPosition(ccp(0, 0))
    self.ui.m_soldierNode:setPosition(ccp(0, 0))
    self.ui.m_renderBg:setContentSize(cc.size(620, 110))

    self.ui.m_nodeCaptain:setVisible(false)
    self.ui.m_icon:removeAllChildren()

    if self.m_data.type == 2 then
        self.ui.m_unUseNode:setVisible(true)
        self.ui.m_tipTxt:setString(getLang("115145"))
        self.ui.m_renderBg:setContentSize(cc.size(620, 110))

        local haveTime = self.m_data.m_arrivalTime - GlobalData:call("getWorldTime")

        if haveTime < 0 then
            self.ui.m_unUseNode:setVisible(false)
            self.ui.m_scienceNode:setVisible(true)
            self.ui.m_scienceTxt:setString(getLang("115219"))
        end
    else
        self.ui.m_moveNode:setVisible(true)
        self.ui.m_icon:removeAllChildren()
        self.ui.m_nameTxt:setString(self.m_data.m_name)

        local numStr = getLang("108557") .. ":" .. self.m_data.m_num
        self.ui.m_armyNum:setString(numStr)

        self:updateSoldier()
        self:setIconView()

        self.ui.m_arrow:setRotation(self.m_data.m_open and 90 or 0)

        self:setTime()
        self.ui.m_lineBg:setVisible(self.m_data.m_open)
    end
end

function SkyCampWarDetailCell:setIconView()
    self.ui.m_nodeCaptain:setVisible(false)

    if self.m_data.m_generals and #self.m_data.m_generals > 0 then
        self.ui.m_icon:removeAllChildren()
        local headIcon =
            CCCommonUtilsForLua:call(
            "makeUserHeadIcon",
            self.m_data.m_uid,
            self.m_data.m_pic,
            self.m_data.m_picfraId,
            self.m_data.m_picVer or 0,
            84
        )
        self.ui.m_icon:addChild(headIcon)
        self.ui.m_nodeCaptain:setVisible(self.m_data.m_isLeader)
    else
        self.ui.m_icon:removeAllChildren()
        local iconName = ArmyController:call("getArmyIconById", self.useArmyId, self.m_data.m_raceType)
        local icon = CCLoadSprite:call("createSprite", iconName)

        CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 84, true)

        self.ui.m_icon:addChild(icon)
    end
end
function SkyCampWarDetailCell:updateSoldier()
    self.useArmyId = ""
    local maxCount = 0
    local count = 0

    -- for index = 1,#self.m_data.m_soldiers do
    --     local  data = self.m_data.m_soldiers[index]
    --     count = tonumber(data.count)
    --     if count > maxCount then
    --         maxCount = count
    --         self.useArmyId = data.armyId
    --     end
    -- end

    if self.m_data.m_open then
        local totalNum = #self.m_data.m_soldiers
        if self.m_data.m_dragon then
            totalNum = totalNum + 1
        end

        if self.m_data.m_NewGenerals then
            totalNum = totalNum + 1
        end

        local num = totalNum

        local row = num / 2 + (num % 2 == 0 and 0 or 1)
        local addH = row * 100 + 60

        --  if self.m_data.m_uid ~= self.myUid and self.isLeader and  (not self.m_data.m_isLeader) and  self.m_team_data.m_battleType == 2 then
        --     addH = addH + 80

        --     local m_cancelBtn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'BTN_lvanniu.png'))
        --     CCCommonUtilsForLua:call('setButtonTitle', m_cancelBtn, _lang('115157'))
        --     m_cancelBtn:addHandleOfControlEvent(function(...) self:onCancelBtnClick() end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        --     m_cancelBtn:setPreferredSize(cc.size(210,50))
        --     m_cancelBtn:setAnchorPoint(ccp(0.5,0.5))
        --     m_cancelBtn:setScale(0.8)
        --     m_cancelBtn:setPosition(ccp(300, -addH+100))
        --     self.ui.m_soldierNode:addChild(m_cancelBtn)
        --     self.ui.m_funNode:setVisible(true)
        --  end

        self.ui.m_moveNode:setPosition(ccp(0, addH))
        self.ui.m_soldierNode:setPosition(ccp(0, addH))

        self.ui.m_renderBg:setContentSize(cc.size(620, 110 + addH))
        -- if self.m_data.m_dragon then
        --     self:set
        -- end
        local j = 0
        local i = 0
        if self.m_data.m_dragon then
            local node = SkyCampWarDetailDragonCell:create(self.m_data.m_dragon)
            node:setPosition(ccp(40, -100))
            j = 1
            self.ui.m_soldierNode:addChild(node)
        end

        if self.m_data.m_NewGenerals then
            local node = SkyCampWarDetailGeneralsCell:create(self.m_data.m_NewGenerals)
            node:setPosition(ccp(40, -100))
            j = j + 1

            if j == 1 then
                node:setPosition(ccp(40, -100))
            elseif j == 2 then
                node:setPosition(ccp(330, -100))
            end

            self.ui.m_soldierNode:addChild(node)
        end

        for k, v in pairs(self.m_data.m_soldiers) do
            local data = {}
            data.army = v
            data.name = self.m_data.m_name
            data.raceType = self.m_data.m_raceType

            local node = SkyCampWarDetailSoldierCell:create(data)
            local rowIndex = math.floor((i + j) / 2)
            local col = (i + j) % 2
            local x = (col == 0) and 40 or 330
            local y = -100 - rowIndex * 100
            node:setPosition(ccp(x, y))
            i = i + 1

            self.ui.m_soldierNode:addChild(node)

            count = tonumber(v.count)
            if count > maxCount then
                maxCount = count
                self.useArmyId = data.armyId
            end
        end
    else
        self.ui.m_funNode:setVisible(false)
        self.ui.m_moveNode:setPosition(ccp(0, 0))
        self.ui.m_soldierNode:setPosition(ccp(0, 0))

        local haveTime = (self.m_data.m_arrivalTime or 0) - GlobalData:call("getWorldTime")
        local totalTime = (self.m_data.m_arrivalTime or 0) - (self.m_data.m_startTime or 0)

        if (haveTime < 0 and self.m_data.m_index == 2) or (not self.m_data.m_canUse) then
            if (haveTime < 0 and self.m_data.m_index == 2) then
                self.ui.m_unUseNode:setVisible(false)
                self.ui.m_scienceNode:setVisible(true)
                self.ui.m_scienceTxt:setString(getLang("115219"))
            end
            self.ui.m_tipTxt:setString(getLang("115145"))
            self.ui.m_tipTxt:setColor(cc.c3b(120, 120, 120))
        else
            self.ui.m_tipTxt:setColor(cc.c3b(169, 183, 189))
        end

        self.ui.m_renderBg:setContentSize(cc.size(620, 110))
    end
end

function SkyCampWarDetailCell:onCancelBtnClick()
    local ctl = require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
    ctl:reqSkyReturn(self.m_data.m_uuid, self.m_team_data.m_teamId, (self.m_team_data.m_isSkyCaravan == 1))
end

function SkyCampWarDetailCell:setTime()
    local haveTime = (self.m_data.m_arrivalTime or 0) - GlobalData:call("getWorldTime")
    local totalTime = (self.m_data.m_arrivalTime or 0) - (self.m_data.m_startTime or 0)

    if haveTime > 0 and (not self.m_data.m_isLeader) then
        self.ui.m_statusTxt:setString(getLang("115136"))
        self.ui.m_proTxt:setString(getLang("115131", CC_SECTOA(haveTime)))
        self.ui.m_funNode:setVisible(self.m_data.m_open)
        local len = (totalTime - haveTime) * 1.0 / totalTime
        len = math.max(len, 1.0)
        self.ui.m_progress:setContentSize(CCSize(346.0 * len, 16))
        self:closeSchedule()
        self.v_scheduleId =
            self:getScheduler():scheduleScriptFunc(
            function(dt)
                self:updateTime(dt)
            end,
            1,
            false
        )
    else
        self.ui.m_proTxt:setString(getLang("115144"))
        self.ui.m_statusTxt:setString(getLang("115144"))
        self.ui.m_funNode:setVisible(false)
    end
end
function SkyCampWarDetailCell:onSpeedClick()
    local qid = (self.m_team_data.m_isSkyCaravan == 1) and "-3" or "-1"
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("UseCDToolView"), "name")
    dict:setObject(CCString:create(self.m_data.m_uuid), "uuid")
    dict:setObject(CCString:create(qid), "qid")
    dict:setObject(CCString:create("1"), "timeFlag")
    dict:setObject(CCString:create(tostring(self.m_data.m_startTime)), "startTime")
    dict:setObject(CCString:create(tostring(self.m_data.m_arrivalTime)), "endTime")
    LuaController:call("openPopViewInLua", dict)
end

function SkyCampWarDetailCell:updateTime(dt)
    local haveTime = self.m_data.m_arrivalTime - GlobalData:call("getWorldTime")
    local totalTime = self.m_data.m_arrivalTime - (self.m_data.m_startTime or 0)

    if haveTime <= 0 then
        self:closeSchedule()
        self.ui.m_proTxt:setString(getLang("115144"))
        self.ui.m_statusTxt:setString(getLang("115144"))
        self.ui.m_funNode:setVisible(false)
        return
    end

    local time = getLang("115131", CC_SECTOA(haveTime))
    self.ui.m_proTxt:setString(time)
    local len = haveTime / totalTime
    len = math.min(1, len)
    len = math.max(0, len)
    self.ui.m_progress:setContentSize(cc.size(345 * (1 - len), 16))
end
function SkyCampWarDetailCell:onGoHomeClick()
end
function SkyCampWarDetailCell:onEnter()
    self:setTime()
end

function SkyCampWarDetailCell:onExit()
    self:closeSchedule()
end

function SkyCampWarDetailCell:closeSchedule()
    -- body
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
end

----------------------------------------------------------------
function SkyCampWarDetailSoldierCell:create(params)
    local view = SkyCampWarDetailSoldierCell.new()
    utils.getExtendClass("Template_ui"):create(view, "SkyCampWarDetailSoldierCell.ccbi", 0, nil, true, {})

    if view:initView(params) then
        return view
    end
end

function SkyCampWarDetailSoldierCell:initView(params)
    self.army = params.army
    self.playerName = params.m_name
    self.raceType = params.m_raceType

    local armyId = self.army.armyId
    local armyName = ArmyController:call("getArmyNameById", tostring(armyId), self.raceType)
    local icon = ArmyController:call("getArmyIconById", tostring(armyId), self.raceType)
    local count = self.army.count

    local num1 = CCCommonUtilsForLua:getPropByIdGroup("arms", tostring(armyId), "level")
    local pic = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))

    self.ui.m_icon:removeAllChildren()
    self.ui.m_nameTxt:setString(armyName)
    self.ui.m_numTxt:setString(CC_CMDITOA(tonumber(count)))

    local tempPic = ""
    if GlobalDataCtr.getPlayerName() == self.playerName then
        local star = ArmyController:call("getStarlvById", armyId)
        tempPic = SoldierIconCell:call("create", icon, 132, armyId, true, tonumber(star))
    else
        local star = self.army.star
        tempPic = SoldierIconCell:call("create", icon, 132, armyId, false, tonumber(star))
    end

    if tempPic then
        tempPic:setScale(0.7)
        self.ui.m_icon:addChild(tempPic)
    end

    self.ui.m_icon:addChild(pic)
    pic:setPositionY(-30)
    return true
end

----------------------------------------------------------------
function SkyCampWarDetailDragonCell:create(params)
    local view = SkyCampWarDetailDragonCell.new()
    utils.getExtendClass("Template_ui"):create(view, "SkyCampWarDetailSoldierCell.ccbi", 0, nil, true, {})

    if view:initView(params) then
        return view
    end
end

function SkyCampWarDetailDragonCell:initView(params)
    self.army = params

    local armyId = self.army.itemId
    local baseId = CCCommonUtilsForLua:getPropById(armyId, "base_id")
    local name = getLang(CCCommonUtilsForLua:getPropById(baseId, "name"))

    self.ui.m_nameTxt:setString(name)

    local intimacy = tonumber(self.army.friendShip)
    local intimacyTotal = tonumber(CCCommonUtilsForLua:getPropById(armyId, "friendship"))
    local per = 0
    if (intimacyTotal > 0) then
        per = intimacy * 100 / intimacyTotal
    end

    local sPer = math.floor(per) .. "%"
    self.ui.m_numTxt:setString(getLang("164330", sPer))

    local num1 = CCCommonUtilsForLua:getPropByIdGroup("arms", tostring(armyId), "level")
    local pic = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num1))

    local picName = CCCommonUtilsForLua:getPropById(baseId, "head_icon") .. ".png"
    local skinId = self.army.skinId

    if skinId ~= "" then
        local DragonSkinManager = Drequire("game.NewDragon.DragonSkin.DragonSkinManager")
        local name = DragonSkinManager:getSkinName(skinId)
        local pic = DragonSkinManager:getSkinHeadIcon(skinId)

        if name and name ~= "" then
            self.ui.m_nameTxt:setString(getLang(name))
        end

        if pic and pic ~= "" then
            picName = pic .. ".png"
        end
    end

    local icon = CCLoadSprite:createSprite(picName)
    if icon then
        icon:setScale(0.7)
        self.ui.m_icon:removeAllChildren()
        self.ui.m_icon:addChild(icon)
    end

    local levelLabel = CCLabelIF:call("create", "")
    levelLabel:call("setHorizontalAlignment", cc.TEXT_ALIGNMENT_LEFT)
    levelLabel:call("setString", "Lv." .. CCCommonUtilsForLua:getPropById(armyId, "level"))
    levelLabel:call("setFontSize", 18)
    levelLabel:call("setColor", cc.c3b(236, 198, 88))
    levelLabel:setPositionY(-30)
    self.ui.m_icon:addChild(levelLabel)

    return true
end

----------------------------------------------------------------
function SkyCampWarDetailGeneralsCell:create(params)
    local view = SkyCampWarDetailGeneralsCell.new()
    utils.getExtendClass("Template_ui"):create(view, "SkyCampWarDetailSoldierCell.ccbi", 0, nil, true, {})

    if view:initView(params) then
        return view
    end
end

function SkyCampWarDetailGeneralsCell:initView(params)
    self.army = params

    local itemId = self.army.generalId
    local marchSkinId = self.army.marchSkinId or ""
    local name = getLang(CCCommonUtilsForLua:getPropById(itemId, "title"))
    local num = getLang(CCCommonUtilsForLua:getPropById(itemId, "name"))
    self.ui.m_nameTxt:setString(name)
    self.ui.m_numTxt:setString(num)

    local pic = CCCommonUtilsForLua:getPropById(itemId, "pic")

    if marchSkinId ~= "" then
        pic = pic .. "_" .. marchSkinId
    end

    local cf = CCLoadSprite:call("getSF", pic .. ".png")

    if not cf then
        pic = "hero_head_1.png"
    end

    local icon = CCLoadSprite:call("createSprite", pic .. ".png")
    self.ui.m_icon:removeAllChildren()
    if icon then
        icon:setScale(0.7)
        self.ui.m_icon:addChild(icon)
    end

    local levelLabel = CCLabelIF:call("create", "")
    levelLabel:call("setHorizontalAlignment", cc.TEXT_ALIGNMENT_LEFT)
    levelLabel:call("setString", "Lv." .. self.army.level)
    levelLabel:call("setFontSize", 18)
    levelLabel:call("setColor", cc.c3b(236, 198, 88))
    levelLabel:setPositionY(-30)
    self.ui.m_icon:addChild(levelLabel)

    return true
end

return SkyCampWarDetailRootView

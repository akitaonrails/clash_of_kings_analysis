--[[
    一键切换控制类
]] 
QuickEquipmentController = class("QuickEquipmentController")

local _instance = nil
MsgGetQuickEquipmentInfo = "Msg_Get_Quick_Equipment_Info"

local json = require("CommonLib.dkjson")

--------------------------- 获取保存数据 Start ---------------------------
local quikcEquipGetInfo = class("quikcEquipGetInfo", LuaCommandBase)
function quikcEquipGetInfo.create()
    local ret = quikcEquipGetInfo.new()
    ret:initWithName("useronkey.get")
    -- ret:putParam("id", CCInteger:create(heroId))
    return ret
end

function quikcEquipGetInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "quikcEquipGetInfo ~~~~~~~~~~", 10)
    if _instance then
        _instance.m_equipLackTbl = nil
        _instance:getInfoListBack(tbl)
    end
    return true
end
--------------------------- 获取保存数据 End ---------------------------

--------------------------- 进行切换 Start ---------------------------
local quikcEquipReloadInfo = class("quikcEquipReloadInfo", LuaCommandBase)
function quikcEquipReloadInfo.create(index, dragonId, arrayId)
    local ret = quikcEquipReloadInfo.new()
    ret:initWithName("useronkey.reload")
    ret:putParam("type", CCInteger:create(index))
    -- 不传龙或阵法的字段则不切换这两项，需要切换则传相应的id
    if dragonId then
        ret:putParam("dragonConfigId", CCString:create(dragonId))
    end
    if arrayId then
        ret:putParam("aormationId", CCString:create(arrayId))
    end
    ret.selectindex = index
    return ret
end

function quikcEquipReloadInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "quikcEquipReloadInfo ~~~~~~~~~~", 10)

    if _instance then
        _instance:retStartReloadInfo(tbl, self.selectindex)
    end
    return true
end
--------------------------- 进行切换 End ---------------------------

--------------------------- 保存数据 Start ---------------------------
local quikcEquipSaveInfo = class("quikcEquipSaveInfo", LuaCommandBase)
function quikcEquipSaveInfo.create(index, dict)
    local ret = quikcEquipSaveInfo.new()
    ret:initWithName("useronkey.save")
    if index then
        ret:putParam("type", CCInteger:create(index))
    end
    if dict then
        ret:putParam("list", dict)
    end

    ret.selectindex = index
    return ret
end

function quikcEquipSaveInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    -- dump(tbl, "quikcEquipSaveInfo ~~~~~~~~~~", 10)
    if _instance then
        _instance.m_equipLackTbl = nil
        CCSafeNotificationCenter:call("postNotification", "quikcEquipSaveInfo_CB")
    end
    LuaController:flyHint("", "", getLang("115894"))    --115894=保存成功
    return true
end
--------------------------- 保存数据 End ---------------------------
--------------------------- 改名 Start ---------------------------
local quickEquipRenameCmd = class('quickEquipRenameCmd', LuaCommandBase)
function quickEquipRenameCmd.create( index, name )
    Dprint('quickEquipRenameCmd.create ', index, name)
    local ret = quickEquipRenameCmd.new()
    ret:initWithName("useronkey.v2_rename")
    ret:putParam("type", CCInteger:create(index))
    ret:putParam("newName", CCString:create(name))
    
    ret.v_groupIndex = index
    ret.v_groupName = name
    return ret
end

function quickEquipRenameCmd:handleReceive( dict )
    local tbl = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end

    -- dump(tbl, 'quickEquipRenameCmd:handleReceive')
    if _instance then
        _instance:ackRenameGroup(self.v_groupIndex, self.v_groupName)
    end
end
--------------------------- 改名 End   ---------------------------
--------------------------- 切换装备 Start ---------------------------
local quikcEquipReloadEquip = class("quikcEquipReloadEquip", LuaCommandBase)
function quikcEquipReloadEquip.create(index)
    Dprint('quikcEquipReloadEquip.create',index)
    local ret = quikcEquipReloadEquip.new()
    ret:initWithName("useronkey.v2_reloadEquip")
    ret:putParam("type", CCInteger:create(index))
    ret.selectindex = index
    return ret
end

function quikcEquipReloadEquip:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "quikcEquipReloadEquip ~~~~~~~~~~")

    if _instance then
        _instance:retStartReloadInfo(tbl, self.selectindex, 'equip')
    end
    return true
end
--------------------------- 切换装备 End ---------------------------
--------------------------- 切换天赋 Start ---------------------------
local quikcEquipReloadTalent = class("quikcEquipReloadTalent", LuaCommandBase)
function quikcEquipReloadTalent.create(index)
    Dprint('quikcEquipReloadTalent.create',index)
    local ret = quikcEquipReloadTalent.new()
    ret:initWithName("useronkey.v2_reloadTalentpoint")
    ret:putParam("type", CCInteger:create(index))
    ret.selectindex = index
    return ret
end

function quikcEquipReloadTalent:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "quikcEquipReloadTalent ~~~~~~~~~~")

    if _instance then
        _instance:retStartReloadInfo(tbl, self.selectindex, 'talent')
        CCSafeNotificationCenter:postNotification("QucikEquipmentCell:refresh", CCInteger:create(self.selectindex))
    end
    return true
end
--------------------------- 切换天赋 End ---------------------------

-- @t|购买新的保存页(useronkey.v2_buy)
--  * @r|nameList|ISFSArray|每一页的数组
--  * 以下为数组中的key
--  * @r|type|int|保存页的编号,例如：1,2,3,4,5,6,7....
--  * @r|name|UtfString|保存页的名称
--------------------------- 购买栏位 Start ---------------------------
local quikcEquipBuyColumn = class("quikcEquipBuyColumn", LuaCommandBase)
function quikcEquipBuyColumn.create()
    Dprint('quikcEquipBuyColumn.create')
    local ret = quikcEquipBuyColumn.new()
    ret:initWithName("useronkey.v2_buy")
    return ret
end

function quikcEquipBuyColumn:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "quikcEquipBuyColumn ~~~~~~~~~~", 10)
    if _instance then
        _instance.m_equipLackTbl = nil
        _instance:getInfoListBack(tbl)
    end
    return true
end
--------------------------- 购买栏位 End ---------------------------


function QuickEquipmentController.getInstance()
    if not _instance then
        _instance = QuickEquipmentController.new()
        _instance:initData()
    end
    return _instance
end

function QuickEquipmentController.purge()
    if _instance then
        _instance = nil
    end
end

function QuickEquipmentController:initData()
    self.settingList = {}
    self.v_vipLimitMin = nil
    self.v_groupData = {{title=getLang("173136")},{title=getLang("173137")},{title=getLang("173138")},{title=getLang("173139")},{title=getLang("173140")},{title=getLang("173141")}}
        -- self.v_groupData = {{title=getLang("128000")},{title=getLang("128001")},{title=getLang("128002")}}
    self.v_groupPrice = {}
    self.equipAllList = {}
end

-- 设置item数据
function QuickEquipmentController:initConfig( dataConfig )
    -- dump(dictToLuaTable(dict),'QuickEquipmentController:initConfig. afdasf')
    if dataConfig then
        local item = dataConfig:objectForKey('user_onekey_reload_switch')
        if item then
            local data = dictToLuaTable(item)
            if data then
                -- dump(data, 'QuickEquipmentController:initConfig 2')
                local list = string.split(data.k1, ';')     --k1 = 功能解锁所需VIP等级(5;10;15)
                if list then
                    for i=1,#list do
                        if self.v_groupData[i] == nil then
                            self.v_groupData[i] = {}
                        end

                        --     self.v_groupData[i].title = getLang('173102')    -- 173102=未命名组合
                        self.v_groupData[i].vipLv = tonumber(list[i]) or 1 
                        if self.v_vipLimitMin==nil or self.v_vipLimitMin>self.v_groupData[i].vipLv then
                            self.v_vipLimitMin = self.v_groupData[i].vipLv
                        end
                    end
                end
                -- k2 = 付费解锁所需金币(2000;3000;4000)
                self.v_groupPrice = string.split(data.k2, ';')
                -- dump(self.v_groupData, 'QuickEquipmentController:initConfig 3 --'..self.v_vipLimitMin)
                -- dump(self.v_groupPrice, 'QuickEquipmentController:initConfig 3 --'..self.v_vipLimitMin)
            end
        end
    end
end

-- 打开UI
function QuickEquipmentController:openUi( )
    if CCCommonUtilsForLua:isFunOpenByKey('user_onekey_reload_switch') then
        if self.v_vipLimitMin and GlobalDataCtr.getPlayerVipLevel()<self.v_vipLimitMin then
            -- 173100=该功能将在您的VIP等级达到{0}后开启\n点击按钮立即前往提高VIP等级！
            local function confirm()
                local vipView = Drequire("game.Vip.VipDetailView"):create()
                PopupViewController:addPopupInView(vipView)
            end

            local view = YesNoDialog:show(getLang("173100", self.v_vipLimitMin), confirm)
            YesNoDialog:showCancelButton(view)
            return
        end 
        if GlobalDataCtr.getPlayerVipEndTime()<getWorldTime() then
            local function confirm()
                local vipView = Drequire("game.Vip.VipDetailView"):create()
                PopupViewController:addPopupInView(vipView)
            end

            -- 173101=您的VIP状态已过期，无法使用该功能
            local view = YesNoDialog:show(getLang("173101"), confirm)
            YesNoDialog:showCancelButton(view)
            return
        end
    end

    local view = nil
    if self:getUserOneKeyChangeSetting() then
        view = Drequire("game.QuickEquipment.QuickEquipment_v2.QuickEquipmentMainView_v2"):create()
    else
        view = Drequire("game.QuickEquipment.QuickEquipmentMainView"):create()
    end
    PopupViewController:addPopupInView(view)
end

-- 获得组数据
function QuickEquipmentController:getGroupData( index )
    if index then
        return self.v_groupData[index]
    end
    return self.v_groupData
end

-- 
function QuickEquipmentController:isCanChange( index )
    Dprint('QuickEquipmentController:isCanChange',index)
    local _data = self:getSettingList(index)
    if _data==nil then
        LuaController:flyHint("", "", getLang("114110"))    --114110=加载中...
        return nil
    end

    if table_is_empty(_data) then
        LuaController:flyHint("", "", getLang("9401046"))   --9401046=此组合尚未设置，暂时无法使用。请前往设置。
        return nil
    end

    if GeneralManager:call("getInstance"):call("checkSkillActivating", "603100") == true then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("167018"))	--167018=您已经激活了决斗技能，无法切换天赋，请您先取消决斗技能
        return false
    end
    
    return true
end

-- 设置当前界面数据,并初始化数据
function QuickEquipmentController:setCurIndex(index)
    self.m_curIndex = index
    self.changeList = {}
    self:getHeroList()

    if self.quick_equip_optimize == nil then
        self.quick_equip_optimize = CCCommonUtilsForLua:isFunOpenByKey("quick_equip_optimize")
    end

    if self.quick_equip_optimize then
        self:initCurEquipData()
    else
        -- 使用之前至少调用过一次 initEquipDataV2 ！！！如果在Cell里使用setCurIndex，View中使用 initEquipDataV2 初始化一次即可
        self:initEquipData()
    end
end

function QuickEquipmentController:getHeroList(refresh)
    -- self.heroList = {}
    if not self.heroList then
        local heros = HeroManager.getHeroInfo()
        self.heroList = {}
        self.heroIdTbl = {}
        for key, hero in pairs(heros) do
            if hero.obtain then
                local tbl = {type = 1}
                tbl.hero = hero
                self.heroList[#self.heroList + 1] = tbl
                self.heroIdTbl[hero.id] = {}
            end
        end
        table.sort(self.heroList, function(a, b)
                return tonumber(a.hero.id) < tonumber(b.hero.id)
            end)

        local tbl = {type = 0}
        -- self.heroList[1] = tbl
        table.insert(self.heroList, 1, tbl)
        self.heroIdTbl[SettingListPlayerId] = {}

    end

    return self.heroList
end

function QuickEquipmentController:getSettingList(index)
    if index then
        return self.settingList[index]
    else
        return self.settingList
    end
end
-- "list" = {
--     1 = {
--         1 = {
--             "equip"      = "d9130e629b924fcb8652a22f44f8ad0d;b2c98da075d447f4b4254376ea4610e7"
--             "id"         = "240020"
--             "knight"     = ""
--             "skill"      = "[{"id":"50001","610000":5},{"600000":5,"id":"50000"},{"622300":1,"620000":5,"620100":5,"id":"50002"}]"
--             "skillpoint" = "0"
--             "type"       = "1"
--         }
--         2 = {
--             "equip"      = "198b1ec698fa4b25ab777eb3dbe15051"
--             "id"         = "53500"
--             "knight"     = ""
--             "skill"      = ""
--             "skillpoint" = "0"
--             "type"       = "1"
--         }
--     }
--     2 = {
--     }
--     3 = {
--     }
-- }
function QuickEquipmentController:getInfoListBack(tblAll)
    local newTbl = {}
    for key, settingList in pairs(tblAll.list or {}) do
        local tbl = {}
        for index, setting in pairs(settingList) do
            tbl[setting.id] = setting
        end
        newTbl[key] = tbl
    end

    self.settingList = newTbl

    -- 【awen】获取组名
    if tblAll.nameList and #tblAll.nameList then
        for i,v in ipairs(tblAll.nameList) do
            -- dump(v, 'QuickEquipmentController:getInfoListBack')
            if tonumber(v.type) and string.len(v.name)>0 then
                if self.v_groupData[tonumber(v.type)]==nil then
                    self.v_groupData[tonumber(v.type)] = {}
                end
                self.v_groupData[tonumber(v.type)].title = v.name
            end
        end
    end
    -- dump(self.v_groupData, 'QuickEquipmentController:getInfoListBack v_groupData')
    if CCCommonUtilsForLua:isFunOpenByKey('user_onekey_reload_switch') then
        CCSafeNotificationCenter:call("postNotification", "QuickEquipmentMainView:initScrollView")
    end
end

-- 拉取数据
function QuickEquipmentController:initSettingListData()
    -- 格式
    -- local settingList = {
    --     {
    --         [SettingListPlayerId] = {
    --             id = SettingListPlayerId,
    --             equip =  "",-- "uuid;uuid;uuid;uuid;uuid;uuid"
    --             skill =  "{}", -- "skill;id|skill;id|skill;id|skill;id"
    --         },
    --         ["53500"] = {
    --             id = "53500",
    --             equip =  "",-- "uuid;uuid;uuid;uuid;uuid;uuid"
    --             skill =  "{}", -- "skill;id|skill;id|skill;id|skill;id"
    --         },
    --         ["53502"] = {
    --             id = "53502",
    --             equip =  "",-- "uuid;uuid;uuid;uuid;uuid;uuid"
    --             skill =  "{}", -- "skill;id|skill;id|skill;id|skill;id"
    --         },
    --     },
    --     {
    --         [SettingListPlayerId] = {
    --             id = SettingListPlayerId,
    --             equip =  "",-- "uuid;uuid;uuid;uuid;uuid;uuid"
    --             skill =  "{}", -- "skill;id|skill;id|skill;id|skill;id"
    --         },
    --         ["53500"] = {
    --             id = "53500",
    --             equip =  "",-- "uuid;uuid;uuid;uuid;uuid;uuid"
    --             skill =  "{}", -- "skill;id|skill;id|skill;id|skill;id"
    --         },
    --         ["53502"] = {
    --             id = "53502",
    --             equip =  "",-- "uuid;uuid;uuid;uuid;uuid;uuid"
    --             skill =  "{}", -- "skill;id|skill;id|skill;id|skill;id"
    --         },
    --     },
    --     {
    --         [SettingListPlayerId] = {
    --             id = SettingListPlayerId,
    --             equip =  "",-- "uuid;uuid;uuid;uuid;uuid;uuid"
    --             skill =  "{}", -- "skill;id|skill;id|skill;id|skill;id"
    --         },
    --         ["53500"] = {
    --             id = "53500",
    --             equip =  "",-- "uuid;uuid;uuid;uuid;uuid;uuid"
    --             skill =  "{}", -- "skill;id|skill;id|skill;id|skill;id"
    --         },
    --         ["53502"] = {
    --             id = "53502",
    --             equip =  "",-- "uuid;uuid;uuid;uuid;uuid;uuid"
    --             skill =  "{}", -- "skill;id|skill;id|skill;id|skill;id"
    --         },
    --     },
    -- }

    -- local json = require("CommonLib.dkjson")
    -- local attachmentId = json.encode(settingList)
    -- dump("attachmentId is: "..tostring(attachmentId))

    -- local tmpStr = cc.UserDefault:getInstance():getStringForKey("myTeststring", "")
    -- if tmpStr == "" then
    --     tmpStr = attachmentId
    -- end
    -- if tmpStr ~= "" then
    --     local json = require("CommonLib.dkjson")
    --     settingList = json.decode(tmpStr)
    --     dump(settingList, "settingList is: ")
    -- end
    -- self.settingList = settingList
    
    self.heroList = nil
    -- 保存技能列表数据，用于比较变动
    self.settingCloneList = {}

    self.knightStoneList = nil
    self:getKnightInfoData()

    local cmd = quikcEquipGetInfo.create()
    cmd:send()
end
-- 切换
function QuickEquipmentController:startReloadInfo(index, dragonId, arrayId, externFunc)
    local function confirm() 
        local cmd
        if self:getUserOneKeyChangeSetting() then
            cmd = quikcEquipReloadInfo.create(index, dragonId, arrayId)
        else
            cmd = quikcEquipReloadInfo.create(index)
        end
        cmd:send()

        if externFunc then externFunc() end
    end

    self:checkConflict(confirm, index)
end

function QuickEquipmentController:checkConflict(confirm, index)
    if self.settingList and self.settingList[index] and self.settingList[index][SettingListPlayerId] then
        local showConfirm = false
        local equips = splitString(self.settingList[index][SettingListPlayerId].equip, ";")
        for _, uuid in ipairs(equips) do
            local equipData = EquipmentController:call("getMyEquipInfoByUuid", uuid)
            if equipData then
                local m_on = equipData:call("getBeOn")
                local heroId = equipData:call("getHeroId")
                if m_on and heroId ~= "" then
                    showConfirm = true
                    break
                end
            end
        end

        if showConfirm then
            YesNoDialog:call("showYesNoFun", getLang("663489"),nil,getLang("cancel_btn_label"),cc.CallFunc:create(confirm),getLang("confirm"))
        else
            confirm()
        end
    else
        confirm()
    end
end

--购买栏位
function QuickEquipmentController:buyColumn()
    local cmd = quikcEquipBuyColumn.create()
    cmd:send()
end

function QuickEquipmentController:retStartReloadInfo(reloadData, index, _type)
    -- dump(reloadData, " reloadData is: ", 10)
    if CCCommonUtilsForLua:isFunOpenByKey('user_onekey_reload_switch') and _type then
        if reloadData.errorList and #reloadData.errorList>0 then
            local view = Drequire("game.QuickEquipment.QuickEquipmentErrorView"):create(_type, reloadData.errorList)
            PopupViewController:addPopupView(view)
        end
    else
        local error_type = tonumber(reloadData.error_type) or 0
        if error_type > 0 then
            local function getName()
                local name
                if reloadData.error_heroId == SettingListPlayerId then
                    name = getLang("169702")    --169702=领主
                else
                    name = CCCommonUtilsForLua:call("getNameById", tostring(reloadData.error_heroId))
                end
                return name
            end

            if error_type == 1 then
                -- 龙语问题
                text = getLang("9440439")               --9440439=您的龙语设置有误，请更改设置后再切换。
            elseif error_type == 2 then
                -- 天赋
                text = getLang("9440438", getName())    --9440438=您的{0}天赋设置有误，请更改设置后再切换。
            elseif error_type == 3 then
                -- 装备
                text = getLang("9440437", getName())    --9440437=您的{0}装备设置有误，请更改设置后再切换。
            elseif error_type == 4 then
                -- 英雄状态异常
                text = getLang("9440441", getName())    --9440441=您的{0}英雄处于出征状态，请召回后再进行切换。
            end
            LuaController:flyHint("", "", text)
            return
        end
    end
    -- 需要更新金币
    local gold = tonumber(reloadData.gold)
    if gold then
        GlobalDataCtr.setPlayerGold(gold)
    end

    local changeHeroList = reloadData.generalList
    if _type=='equip' then
        LuaController:flyHint("", "", getLang("173131"))    --173131=装备切换成功！
    elseif _type=='talent' then
        LuaController:flyHint("", "", getLang("173130"))    --173130=天赋切换成功！
    else    
        local _group = self:getGroupData(index)
        local _tip = getLang("105276")                  --105276=切换成功
        if _group then
            _tip = getLang("660504", _group.title)      --660504=已切换至 {0}
        end
        LuaController:flyHint("", "", _tip)
    end

    CCSafeNotificationCenter:postNotification("QuickSwitchEquipmentLayer:setSelect")
    
    local settingList = self.settingList[index]
    local changeHero = {}
    if settingList[SettingListPlayerId] then
        changeHero[SettingListPlayerId] = settingList[SettingListPlayerId].equip or ""
    end
    for _, heroId in pairs(changeHeroList or {}) do
        changeHero[heroId] = settingList[heroId].equip or ""
    end

    -- 先把相关英雄的装备全部卸下
    for i = 1, 7 do
        local idList = EquipmentController:call("FindEquipmentsByType",i - 1)
        local newTbl = {}
        for index, key in pairs(idList) do
            local equipData = EquipmentController:call("getMyEquipInfoByUuid",key)
            local m_on = equipData:call("getBeOn")
            if m_on then
                local heroId = equipData:call("getHeroId")
                if heroId == "" then
                    heroId = SettingListPlayerId
                end

                --新版本 如果部位相同，则脱下，否则不脱下
                if changeHero[heroId] then
                    if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") then
                        --获取装备部位
                        local nowSite = equipData:call("getSite")
                        local tbl = string.split(changeHero[heroId], ";")
                        for _, uuid in pairs(tbl) do
                            if uuid ~= "" and uuid ~= key then
                                local changeEquipData = EquipmentController:call("getMyEquipInfoByUuid",uuid)
                                if changeEquipData and changeEquipData:call("getSite") == nowSite then
                                    equipData:call("setBeOn", false)
                                end
                            end
                        end
                    else
                        equipData:call("setBeOn", false)
                    end
                end
            end
        end
    end

    -- 把相关英雄装备再次穿戴
    for id, equipStr in pairs(changeHero) do
        local tbl = string.split(equipStr, ";")
        local heroId = ""
        if id ~= SettingListPlayerId then
            heroId = id
        end
        for _, uuid in pairs(tbl) do
            if uuid ~= "" then
                local equipData = EquipmentController:call("getMyEquipInfoByUuid",uuid)
                if equipData then
                    equipData:call("setBeOn", true)
                    equipData:call("setHeroId", heroId)
                end
            end
        end
    end

    --进行装备作用号刷新
    EquipmentController:call("getInstance"):call("MakeEffectValue")

    -- 龙韵石切换
    -- 组装模拟数据
    if settingList[SettingListPlayerId] then
        local newKid = tonumber(settingList[SettingListPlayerId].knight or "")
        if newKid then
            local knightInstance = KnightTitleController:call("getInstance")
            if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") then
                --计算数量是否满足 ，不满足则不切换
                local kInfo = knightInstance:call("getKnightInfoById", newKid)
                -- 上古 已经激活过 无需再激活
                if kInfo and 2 == kInfo:call("getType") and kInfo:call("getBeUnlocked") then
                    local tbl = {knightId = tostring(newKid)}
                    local dict = luaToDict(tbl)
                    knightInstance:call("retPutOnKnightTitle", dict)
                else
                    local bedgeIdVec = kInfo:getProperty("mateVec")
                    local needNum,haveNum = QuickEquipmentController.getInstance():calculateBedgeNum(bedgeIdVec)
                    if haveNum >= needNum then
                        local curKid = knightInstance:call("getCurrentOnId")
                        if curKid ~= newKid then
                            local tbl = {knightId = tostring(newKid)}
                            local dict = luaToDict(tbl)
                            knightInstance:call("retPutOnKnightTitle", dict)
                        end
                    end
                end
            else
                local curKid = knightInstance:call("getCurrentOnId")
                if curKid ~= newKid then
                    local tbl = {knightId = tostring(newKid)}
                    local dict = luaToDict(tbl)
                    knightInstance:call("retPutOnKnightTitle", dict)
                end
            end
        end
    end


    -- skillgeneralList 天赋改变的英雄列表
    local changeHeroList = reloadData.skillgeneralList
    -- dump(changeHeroList, "reloadData.skillgeneralList is:", 10)
    local settingList = self.settingList[index]

    local onekey_talent_v2 = CCCommonUtilsForLua:isFunOpenByKey("onekey_talent_v2")
    local changeHero = {}
    for heroId, leftPointNum in pairs(changeHeroList or {}) do
        if settingList[heroId] then
            if onekey_talent_v2 then
                local skillIndex = atoi(settingList[heroId].skillIndex)
                if heroId == SettingListPlayerId and skillIndex > 0 then
                    -- 切换领主天赋页
                    local mapSG = GlobalData:call("shared"):getProperty("generals")    -- map<string,GeneralInfo>
                    local m_info = table.firstvalue(mapSG)    -- GeneralInfo
                    -- local curMapIdx = m_info:getProperty("curMapIdx")
                    m_info:setProperty("curMapIdx", skillIndex-1)

                    -- 切换天赋后刷新数据
                    GeneralManager:call("resetGeneralSkillEffectValue")
                    GeneralManager:call("resetSkillCDMap")
                end
            else
                if settingList[heroId].skill and settingList[heroId].skill ~= "" then
                    local skillTbl = json.decode(settingList[heroId].skill)
                    -- dump(skillTbl, "1111111111 skillTbl is: ", 10)
                    if heroId == SettingListPlayerId then
                        -- 领主技能
                        for i, temp in pairs(skillTbl) do
                            for key, level in pairs(temp) do
                                temp[key] = tostring(level)
                            end
                        end
                        local array = luaToArray(skillTbl)
    
                        local mapSG = GlobalData:call("shared"):getProperty("generals") --map<string,GeneralInfo>
                        local m_info = table.firstvalue(mapSG)--GeneralInfo
                        local curMapIdx = m_info:getProperty("curMapIdx")
    
                        -- m_info:call("resetGsmLevel", curMapIdx, "50000")
                        -- m_info:call("resetGsmLevel", curMapIdx, "50001")
                        -- m_info:call("resetGsmLevel", curMapIdx, "50002")
                        -- 特殊天赋不能被重置
                        self:resetGsmLevel(m_info, curMapIdx, "50000")
                        self:resetGsmLevel(m_info, curMapIdx, "50001")
                        self:resetGsmLevel(m_info, curMapIdx, "50002")
                        m_info:call("setAbilityByIdx", array, curMapIdx)
                    else
                        -- 英雄技能
                        local talent = HeroManager.getHeroTalentInfo(heroId)
                        local heroInfo = HeroManager.getHeroInfo()[heroId]
                        heroInfo.talentPoint = tonumber(leftPointNum) or 0
                        for key, _ in pairs(talent) do
                            talent[key] = nil
                        end
                        for i, tmp in pairs(skillTbl) do
                            for key, level in pairs(tmp) do
                                if key ~= "id" then
                                    talent[key] = level
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

function QuickEquipmentController:resetGsmLevel(generalInfo, curMapIdx, abilityId)
    local superMap = generalInfo:getProperty("generalSkillMaps")
    local map1 = superMap[curMapIdx] -- std::map<std::string, std::map<std::string, GeneralSkillInfo*>>
    local map2 = map1[abilityId] -- std::map<std::string, GeneralSkillInfo*>
    if map2 == nil then
        return
    end

    -- 特殊天赋不能被重置
    for key, value in pairs(map2) do
        local source = atoi(CCCommonUtilsForLua:getPropByIdGroup("sk", key, "source"))
        if source == 1 then -- 排除科技、列王传技能
            value:setProperty("level", 0)
        end
    end
end

-- 保存
function QuickEquipmentController:saveQuickEquipInfo()
    local cmd = quikcEquipSaveInfo.create()
    cmd:send()
end

function QuickEquipmentController:getEquipData()
    return self.equipData
end

function QuickEquipmentController:initEquipData()
    local equipData = {}
    local equipAllList = {}
    for i = 1, 7 do
        local idList = EquipmentController:call("FindEquipmentsByType",i - 1)
        local newTbl = {}
        for index, key in pairs(idList) do
            
            local equipData = EquipmentController:call("getMyEquipInfoByUuid",key)
            local universal = tonumber(equipData:call("getUniversal")) or 0   --非套装
            if universal ~= 1 then
                local tbl = {}
                tbl.equipData = equipData
                tbl.level = tonumber(equipData:call("getLevel"))
                tbl.isSuit = equipData:call("isSuitEquip")
                tbl.isHero = equipData:call("isHeroEquip")
                tbl.m_on = false
                tbl.m_heroId = ""
                newTbl[key] = tbl
                equipAllList[key] = tbl
            end
        end
        equipData[i] = newTbl
    end
    local curSetting = self.settingList[self.m_curIndex]

    local hasError = false
    for _, heroInfo in pairs(curSetting) do
        local equipTbl = string.split(heroInfo.equip, ";")
        for key, equipId in pairs(equipTbl) do
            if equipId ~= "" then
                if equipAllList[equipId] then
                    equipAllList[equipId].m_on = true
                    equipAllList[equipId].m_heroId = heroInfo.id
                else
                    -- 有装备不存在
                    -- dump("has error with equip heroId is: "..heroInfo.id)
                    hasError = true
                end
            end
        end
    end
    self.equipData = equipData

    if hasError then
        self:saveSettingData()
    end
end

-- equipAllList 改为缓存，避免频繁生成，initView时调用一次即可
function QuickEquipmentController:initEquipDataV2()
    local count = 0
    self.equipAllList = {}
    self.equipData = {}
    local callback = function (equipInfo)
        local realIndex = equipInfo:call("getSite") + 1
        if not self.equipData[realIndex] then
            self.equipData[realIndex] = {}
        end

        local equipData = self.equipData[realIndex]
        count = count + 1
        local universal = tonumber(equipInfo:call("getUniversal")) or 0   --非套装
        if universal ~= 1 then
            local tbl = {}
            tbl.equipData = equipInfo
            tbl.level = tonumber(equipInfo:call("getLevel"))
            tbl.isSuit = equipInfo:call("isSuitEquip")
            tbl.isHero = equipInfo:call("isHeroEquip")
            tbl.m_on = false
            tbl.m_heroId = ""
            local key = equipInfo:call("getUuid")
            equipData[key] = tbl
            self.equipAllList[key] = tbl
        end
    end

	local handler = luaRegisterHandler(callback)
	EquipmentController:call("dumpMyEquipsForLua", handler)
end

function QuickEquipmentController:initCurEquipData()
    local curSetting = self.settingList[self.m_curIndex]

    -- 重置状态
    for key, value in pairs(self.equipAllList) do
        value.m_on = false
        value.m_heroId = ""
    end
    
    local hasError = false
    for _, heroInfo in pairs(curSetting) do
        local equipTbl = string.split(heroInfo.equip, ";")
        for key, equipId in pairs(equipTbl) do
            if equipId ~= "" then
                if self.equipAllList and self.equipAllList[equipId] then
                    self.equipAllList[equipId].m_on = true
                    self.equipAllList[equipId].m_heroId = heroInfo.id
                else
                    -- 有装备不存在
                    -- dump("has error with equip heroId is: "..heroInfo.id)
                    hasError = true
                end
            end
        end
    end
    -- self.equipData = equipData

    if hasError then
        self:saveSettingData()
    end
end

function QuickEquipmentController:initSettingData()

end

function QuickEquipmentController:saveEquipItemData()
    local data = {}
    for eType, equipList in pairs(self.equipData) do
        for key, equip in pairs(equipList) do
            if equip.m_on then
                local heroId = equip.m_heroId
                if not data[heroId] then
                    data[heroId] = tostring(key)
                else
                    data[heroId] = data[heroId]..";"..tostring(key)
                end
            end
        end
    end

    -- 当前选中数据
    local settingList = self.settingList[self.m_curIndex]
    local equipChangeList = {}          -- 装备改变列表

    -- 根据英雄列表整理数据
    for heroId, _ in pairs(self.heroIdTbl) do
        if not settingList[heroId] then
            settingList[heroId] = {}
            settingList[heroId].equip = ""
            settingList[heroId].skill = ""
            self.heroIdTbl[heroId].equipChagne = true
        end
        if data[heroId] then
            -- 该英雄有装备，则进行比较
            if data[heroId].equip ~= settingList[heroId].equip then
                settingList[heroId].equip = data[heroId]
                self.heroIdTbl[heroId].equipChagne = true
            end
        else
            -- 无装备，则判断之前是否有装备
            if settingList[heroId].equip ~= "" then
                settingList[heroId].equip = ""
                self.heroIdTbl[heroId].equipChagne = true
            end
        end
    end

end

function QuickEquipmentController:saveTalentData(heroId)
    local talentData = self:getCloneSettingSkillData(heroId)
    local newTbl = {}
    for groupdId, talentInfo in pairs(talentData) do
        local tbl = {}
        tbl = clone(talentInfo)
        tbl.id = groupdId
        newTbl[#newTbl+1] = tbl
    end
    -- dump(newTbl, "QuickEquipmentController:saveTalentData newTbl is: ")
    local data = json.encode(newTbl)
    -- dump(data, "QuickEquipmentController:saveTalentData data is: ")
    
    local settingList = self.settingList[self.m_curIndex]
    if not settingList[heroId] or settingList[heroId].skill ~= data then
        if not settingList[heroId] then
            settingList[heroId] = {}
            settingList[heroId].equip = ""
            settingList[heroId].skill = ""
        end
        settingList[heroId].skill = data
        -- self.heroIdTbl[heroId].talentChagne = true
    end

    local newTbl = {{id = heroId, skill = data}}
    local dict = luaToArray(newTbl)
    local cmd = quikcEquipSaveInfo.create(self.m_curIndex, dict)
    cmd:send()
end

function QuickEquipmentController:saveTalentDataV2(heroId, skillIndex)
    local newTbl = {{id = heroId, skillIndex = skillIndex}}
    local paramArr = CCArray:create()
    for index, value in ipairs(newTbl) do
        local dict = luaToDict4Cmd(value)
        if dict then
            paramArr:addObject(dict)
        end
    end
    
    local settingList = self.settingList[self.m_curIndex]
    if not settingList[SettingListPlayerId] then
        settingList[SettingListPlayerId] = {}
    end
    settingList[SettingListPlayerId].skillIndex = tostring(skillIndex)

    local cmd = quikcEquipSaveInfo.create(self.m_curIndex, paramArr)
    cmd:send()
end

function QuickEquipmentController:saveSettingData()
    self:saveEquipItemData()

    local settingList = self.settingList[self.m_curIndex]
    local newTbl = {}
    -- 根据变化列表组装数据
    for heroId, changeTbl in pairs(self.heroIdTbl) do
        if changeTbl.equipChagne then
            changeTbl.equipChagne = false
            local tbl = {}
            tbl.id = heroId
            tbl.equip = settingList[heroId].equip
            newTbl[#newTbl+1] = tbl
        end
    end

    local dict = luaToArray(newTbl)
    local cmd = quikcEquipSaveInfo.create(self.m_curIndex, dict)
    cmd:send()
end

-- 天赋部分逻辑
function QuickEquipmentController:getCloneSettingData(heroId, beRefresh)
    if beRefresh then
        self.settingCloneList[heroId] = nil
    end
    if not self.settingCloneList[heroId] then
        local settingList = self.settingList[self.m_curIndex] or {}
        if not settingList[heroId] then
            settingList[heroId] = {}
            settingList[heroId].skill = "{}"
        end
        local tbl = {}
        tbl.skill = {}
        local data = json.decode(settingList[heroId].skill) or {}
        
        for _, skillInfo in pairs(data) do
            tbl.skill[skillInfo.id] = skillInfo
            skillInfo.id = nil
        end
        self.settingCloneList[heroId] = tbl
    end
    return self.settingCloneList[heroId]
end

function QuickEquipmentController:getCloneSettingSkillData(heroId, beRefresh)
    return self:getCloneSettingData(heroId, beRefresh).skill
end

function QuickEquipmentController:getSettingKnightData()
    local settingList = self.settingList[self.m_curIndex]
    return (settingList[SettingListPlayerId] or {}).knight or "0"
end

-- 获取当前配置下所选的天赋页
function QuickEquipmentController:getSettingSkillIndex()
    local settingList = self.settingList[self.m_curIndex]
    return settingList[SettingListPlayerId] and atoi(settingList[SettingListPlayerId].skillIndex) or 0
end


-- 获取自身的龙玉石列表数据
function QuickEquipmentController:getKnightInfoData()
    if not self.knightStoneList then
        self.knightStoneList = {}
        self.knightIdList = {}
        -- 获取全部可用龙韵石

        local m_curList = KnightTitleController:call("getShowKnightListRank")
        local knightIds = {}    -- 可用id列表
        local stoneList = {}    -- 可用石头列表
        local classOpenVec = {}

        local function checkHasStone(id)
            if stoneList[id] == nil then
                local info = ToolController:call("getToolInfoByIdForLua", id)
                if info:call("getCNT") > 0 then
                    stoneList[id] = true
                else
                    stoneList[id] = false
                end
            end

            return stoneList[id]
        end
        local knightInstance = KnightTitleController:call("getInstance")
        for i = 1, #m_curList do            -- 阶 列表
            -- classOpenVec[#classOpenVec + 1] = {}
            local tbl = {}
            tbl.rank = m_curList[i]
            tbl.dataList = {}
            tbl.openState = false
            --todo
            local knightIds = KnightTitleController:call("getShowKnightIdsByRank", tbl.rank)
            
            for index, kid in pairs(knightIds) do           -- 该阶龙语列表
                local kInfo = knightInstance:call("getKnightInfoById", kid)
                if kInfo then
                    local _type = kInfo:call("getType")   -- 1、普通，2、上古， 3限时
                    if _type == 3 then
                    elseif _type == 2 then
                        -- 限时 或者 未激活的上古 不予显示
                        if kInfo:call("getBeUnlocked") then
                            local tmp = {}
                            local bedgeIdVec = kInfo:getProperty("mateVec")    -- 需求的组合列表
                            tmp.bedgeIdVec = bedgeIdVec
                            tmp.knightId = kid
                            tmp.type = _type
                            tmp.isUnlocked = true
                            tbl.dataList[#tbl.dataList + 1] = tmp

                            -- 增加一个kid的索引表，方便查询
                            self.knightIdList[kid] = tmp
                        end
                    elseif kInfo:call("isBuildLvConditionOkToUnlock") then
                        local bedgeIdVec = kInfo:getProperty("mateVec")    -- 需求的组合列表
                        local has = true
                        for _, id in pairs(bedgeIdVec) do       -- 需求龙韵石列表
                            if checkHasStone(id) == false then
                                has = false
                                break
                            end
                        end
                        if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") or has then
                            local tmp = {}
                            tmp.bedgeIdVec = bedgeIdVec
                            tmp.knightId = kid
                            tmp.type = _type
                            tbl.dataList[#tbl.dataList + 1] = tmp

                            -- 增加一个kid的索引表，方便查询
                            self.knightIdList[kid] = tmp
                        end
                    end
                end
            end
            self.knightStoneList[#self.knightStoneList + 1] = tbl
        end
    end

    return self.knightStoneList, self.knightIdList
end

function QuickEquipmentController:saveKnightData(knightId)
    local newTbl = {{id = SettingListPlayerId, knight = tostring(knightId)}}
    local dict = luaToArray(newTbl)
    local cmd = quikcEquipSaveInfo.create(self.m_curIndex, dict)
    cmd:send()
    local settingList = self.settingList[self.m_curIndex]
    if not settingList[SettingListPlayerId] then
        settingList[SettingListPlayerId] = {}
    end
    settingList[SettingListPlayerId].knight = tostring(knightId)
end

function QuickEquipmentController:getSettingDragonData()
    local settingList = self.settingList[self.m_curIndex]
    return (settingList[SettingListPlayerId] or {}).dragonConfigId or "0"
end

function QuickEquipmentController:saveDragonData(dragonId)
    local newTbl = {{ id = SettingListPlayerId, dragonConfigId = tostring(dragonId) }}
    local dict = luaToArray(newTbl)
    local cmd = quikcEquipSaveInfo.create(self.m_curIndex, dict)
    cmd:send()
    local settingList = self.settingList[self.m_curIndex]
    if not settingList[SettingListPlayerId] then
        settingList[SettingListPlayerId] = {}
    end
    settingList[SettingListPlayerId].dragonConfigId = tostring(dragonId)
end

function QuickEquipmentController:checkChangeData(index)
    if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") then 
        return 0
    end
    local settingList = self.settingList[index]
    if settingList==nil then
        return
    end
    -- dump(settingList, " checkChangeData settingList is: ")

    -- -- 检查装备,暂不需要
    -- local equipData = {}
    -- local equipAllList = {}
    -- for i = 1, 7 do
    --     local idList = EquipmentController:call("FindEquipmentsByType",i - 1)
    --     local newTbl = {}
    --     for index, key in pairs(idList) do
    --         local equipData = EquipmentController:call("getMyEquipInfoByUuid",key)
    --         local universal = tonumber(equipData:call("getUniversal")) or 0   --非套装
    --         if universal ~= 1 then
    --             local tbl = {}
    --             tbl.equipData = equipData
    --             tbl.level = tonumber(equipData:call("getLevel"))
    --             tbl.isSuit = equipData:call("isSuitEquip")
    --             tbl.m_on = false
    --             tbl.m_heroId = ""
    --             newTbl[key] = tbl
    --             equipAllList[key] = tbl
    --         end
    --     end
    --     equipData[i] = newTbl
    -- end
    -- local curSetting = self.settingList[index]

    local skillChangeNum = 0
    -- 检查天赋
    local HeroManager = require("game.hero.HeroManager")
    for heroId, setting in pairs(settingList) do
        if setting.skill and setting.skill ~= "" then
            local skill = json.decode(setting.skill)
            -- dump(skill, " skill heroId: "..tostring(heroId))
            -- 保存技能点了，进行比较
            if heroId == SettingListPlayerId then   --领主
                -- 技能套了好多层，要疯了，晕死中！
                -- generals = {
                --     key = {           -- generalSkillMaps 角色列表，此处为主角 generalSkillMaps
                --         0 = {           -- 技能组列表(用于切换技能)
                --             "天赋系id_1" = {
                --                 "具体技能id_1" = {
                --                     getProperty("level")
                --                 },
                --                 "具体技能id_2" = {...}
                --             },
                --             "天赋系id_2" = {...}
                --         },
                --         1 = {...}
                --     },
                -- }
                local mapSG = GlobalData:call("shared"):getProperty("generals") --map<string,GeneralInfo>
                -- dump( mapSG, " mapSG is: ", 10)
                local info = table.firstvalue(mapSG)--GeneralInfo
                -- dump( info, " info is: ", 10)
                local tempSuperMap = info:getProperty("generalSkillMaps")

                -- dump( tempSuperMap, " tempSuperMap is: ", 10)
                local curMapIdx = info:getProperty("curMapIdx")
                -- dump( curMapIdx, " curMapIdx is: ", 10)

                local curSkillList = tempSuperMap[curMapIdx]
                local goOnCheck = true
                for _, skillList in pairs(skill) do
                    if goOnCheck then
                        local talent = curSkillList[skillList.id] -- 英雄天赋
                        -- dump(GeneralSkillInfoList, "GeneralSkillInfoList")
                        skillList.id = nil
                        for skillId, level in pairs(skillList) do
                            -- if talent[skillId] then
                            --     dump("主角 skillId:"..skillId.." level is: "..tostring(talent[skillId]:getProperty("level")).." save level is: "..level)
                            -- else
                            --     dump("主角 skillId:"..skillId.." not exist".." save level is: "..level)
                            -- end
                            if CCCommonUtilsForLua:isFunOpenByKey("New_user_onekey_reload_switch") then
                                if talent[skillId]:getProperty("level") ~= tonumber(level) then
                                    skillChangeNum = skillChangeNum + 1
                                    goOnCheck = false
                                    break
                                end
                            else
                                if not talent[skillId] or talent[skillId]:getProperty("level") < tonumber(level) then
                                    -- dump("主角 talent["..tostring(skillId).."] is: "..tostring(talent[skillId]).. " and hero level is: "..tostring(level))
                                    skillChangeNum = skillChangeNum + 1
                                    goOnCheck = false
                                    break
                                end
                            end
                        end
                    else
                        break
                    end
                end
            else
                local talent = HeroManager.getHeroTalentInfo(heroId)
                local heroInfo = HeroManager.getHeroInfo()[heroId]
                -- dump(talent, "hero talent is: ")
                -- 检测技能是否都存在
                local goOnCheck = true
                for _, skillList in pairs(skill) do
                    if goOnCheck then
                        skillList.id = nil
                        -- dump(skillList, " skillList is: ")
                        for skillId, level in pairs(skillList) do
                            if not talent[skillId] or talent[skillId] < tonumber(level) then
                                -- dump("英雄["..getLang(heroInfo.name).."] talent["..tostring(skillId).."] is: "..tostring(talent[skillId]).. " and hero level is: "..tostring(level))
                                skillChangeNum = skillChangeNum + 1
                                goOnCheck = false
                                break
                            end
                        end
                    else
                        break
                    end
                end
            end
        end
    end

    -- dump("skillChangeNum is: "..tostring(skillChangeNum))
    return skillChangeNum
end

-- 【awen】请求修改组名
function QuickEquipmentController:reqRenameGroup( index,name )
    local cmd = quickEquipRenameCmd.create(index, name)
    cmd:send()
end

-- 【awen】处理修改组名
function QuickEquipmentController:ackRenameGroup( index,name )
    self.v_groupData[index].title = name
    CCSafeNotificationCenter:postNotification("QucikEquipmentCell:refresh", CCInteger:create(index))
end

-- 【awen】请求切换装备
function QuickEquipmentController:reqReloadEquip( index )
    local function confirm() 
        local cmd = quikcEquipReloadEquip.create(index)
        cmd:send()
    end
    self:checkConflict(confirm, index)
end

-- 【awen】请求切换天赋
function QuickEquipmentController:reqReloadTalent( index )
    local cmd = quikcEquipReloadTalent.create(index)
    cmd:send()
end

function QuickEquipmentController:getEquipLackTbl(  )
    --领主数量 SettingListPlayerId
    --英雄数量
    --龙晶
    Dprint("QuickEquipmentController:getEquipLackTbl cjy 1")
    if self.m_equipLackTbl then
        Dprint("QuickEquipmentController:getEquipLackTbl 2")
        return self.m_equipLackTbl
    end
    Dprint("QuickEquipmentController:getEquipLackTbl 3")
    local settingList = QuickEquipmentController.getInstance():getSettingList()
    -- dump(settingList, "settingListsettingListsettingList")
    for a,b in pairs(settingList) do
        local generalEquipNum = 0
        local crystalNum = 0
        local dragonNum = 0
        local herpEquipTbl = {}
        local heroEquipNum = 0
        for k,v in pairs(b) do
            if k == SettingListPlayerId then -- 领主
                if v.equip and "" ~= v.equip then
                    local equipTbl = string.split(v.equip, ";")
                    generalEquipNum = #equipTbl
                end
                if v.knight and "" ~= v.knight and "0" ~= v.knight then
                    crystalNum = 1
                end
                if v.dragonConfigId and v.dragonConfigId ~= "0" and v.dragonConfigId ~= "" then
                    dragonNum = 1
                end
            else
                heroEquipNum = heroEquipNum + 6
                if v.equip and "" ~= v.equip then
                    local equipTbl = string.split(v.equip, ";")
                    heroEquipNum = heroEquipNum - #equipTbl
                    herpEquipTbl[k] = 6 - #equipTbl
                else
                    herpEquipTbl[k] = 6
                end
            end
        end
        local tempTbl = {}
        tempTbl["generalLackEquipNum"] = 7 - generalEquipNum
        tempTbl["heroLackEquipNum"] = heroEquipNum
        tempTbl["crystalLackNum"] = 1 - crystalNum
        tempTbl["dragonLackNum"] = 1 - dragonNum
        tempTbl["heroDetail"] = herpEquipTbl
        if not self.m_equipLackTbl then
            self.m_equipLackTbl = {}
        end
        self.m_equipLackTbl[a] = tempTbl
    end
    Dprint("generalEquipNum ",generalEquipNum, heroEquipNum, crystalNum)
    -- dump(self.m_equipLackTbl, "self.m_equipLackTblself.m_equipLackTbl")
    return self.m_equipLackTbl or {}
end

-- 计算激活需要的龙韵石数量 和 可分解龙韵石的数量
function QuickEquipmentController:calculateBedgeNum(m_bedgeIdVec)
    -- dump(m_bedgeIdVec, "m_bedgeIdVec, ")
    local size = #m_bedgeIdVec
    local needNum = 0
    local haveNum = 0

    for i = 1, size do
        local info = ToolController:call("getToolInfoByIdForLua", m_bedgeIdVec[i])
        local cnt = 1
        local level = (tonumber(info:getProperty("para5")) or 0) - 1 -- 等级文本
        -- Dprint("@@ needNum :",m_bedgeIdVec[i],level, math.pow(2,level))

        if level > 0 then
            needNum = needNum + math.pow(2,level) * cnt  -- 换算成1级龙韵石的数量
        else
            needNum = needNum + cnt
        end
    end

    local resLists = ToolController:call("getInstance"):getProperty("m_typeTools")
    local tmpVec = resLists[19]

    for i,v in ipairs(tmpVec) do
        local info = ToolController:call("getToolInfoByIdForLua", v)
        local cnt = info:call("getCNT")
        local level = (tonumber(info:getProperty("para5")) or 0) - 1 -- 等级文本
        -- Dprint("@@ have :",i,v,cnt,level, math.pow(2,level))

        if level > 0 then
            haveNum = haveNum + math.pow(2,level) * cnt  -- 换算成1级龙韵石的数量
        else
            haveNum = haveNum + cnt
        end
    end

    Dprint("@@. need@have. ",needNum, haveNum)
    return needNum,haveNum
end 

-- 获取玩家一键换装的设置
function QuickEquipmentController:getUserOneKeyChangeSetting()
    local isOn = UserSettingController.getUserSettingByKey("new_onekey_change")
    return isOn
end

return QuickEquipmentController


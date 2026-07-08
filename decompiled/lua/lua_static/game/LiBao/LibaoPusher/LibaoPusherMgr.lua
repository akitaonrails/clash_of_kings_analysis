-- @Author: tangwen
-- @Desc:   推送礼包管理界面
-- @Note:   None

local PushHandler = {}

local PushTypeMap = {
    ["137"] = "default", -- 攻城失败推送的礼包
    ["1"] = "ex_libao1", -- 整点类型
    ["3"] = "build_lvup", -- 建筑升级,
    ["4"] = "libao_sg_trigger", -- 由礼包触发礼包链里的下组礼包,
    ["139"] = "ft_lucky_draw", -- 阵法弹窗礼包
    ["16"] = "building_completed", -- 建造完成
    ["140"] = "sky_lv", -- 天空之境到达X等级
    ["141"] = "draw_general", -- 招募到指定英雄
    ["142"] = "compose_general", -- 合成获得指定英雄
    ["143"] = "kill_monster_level", -- 首次击杀X级野怪
    ["144"] = "pvp_fail", -- 首次PVP战败
    ["145"] = "fight_super_camp", -- 攻打超级营地第一次失败
    ["146"] = "fight_year_boss", -- 攻打年兽第一次失败
}

local LibaoPusherMgr = class("LibaoPusherMgr")


local _instance = nil
function LibaoPusherMgr.getInstance()
    if _instance == nil then
        _instance = LibaoPusherMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LibaoPusherMgr:ctor()
    self:reset()

    LiBaoController.getInstance():getLibaoReadyEvent():add(self.onLibaoReady,self)

    require("game.LiBao.ModifyLibaoMgrV1").getInstance():getAfterPayExchangeId():add(self.afterBuyLibao,self)
end

function LibaoPusherMgr:afterBuyLibao( exchangeId )
    local mgrIns = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
    local libaoIns = LiBaoController.getInstance()
    for _,v in ipairs(self.m_all_limit_libao or {}) do
        if v:getLibaoId() == exchangeId then
            local cur,max = mgrIns:getLiBaoBuyTimesById(exchangeId),libaoIns:getLiBaoMaxCountById(exchangeId)
            cur = cur or 0
            max = max or 0
            if max > 0 and cur >= max then
                v:setInValid()
                self:getAfterBuyEvent():emit()
            end
            break
        end
    end
end

function LibaoPusherMgr:getAfterBuyEvent(  )
    local afterBuyEvent = self.m_afterBuyEvent
    if not afterBuyEvent then
        afterBuyEvent = utils.getEventClass(  ):create()
        self.m_afterBuyEvent = afterBuyEvent
    end
    return afterBuyEvent
end

function LibaoPusherMgr:getCreateIconEvent(  )
    local createIconEvent = self.m_createIconEvent
    if not createIconEvent then
        createIconEvent = utils.getEventClass(  ):create()
        self.m_createIconEvent = createIconEvent
    end
    return createIconEvent
end

function LibaoPusherMgr:getCloseViewEvent(  )
    local closeViewEvent = self.m_closeViewEvent
    if not closeViewEvent then
        closeViewEvent = utils.getEventClass(  ):create()
        self.m_closeViewEvent = closeViewEvent
    end
    return closeViewEvent
end

function LibaoPusherMgr:reset(  )
    self.m_openFlag = nil
    self.m_all_limit_libao = nil
    self.m_exactlyTimePushFlag = nil
end

function LibaoPusherMgr:purge()
    self:reset()
end

function LibaoPusherMgr:onLibaoReady(  )
    if self:getCrossServerFlag() then
        return
    end

    local all_libao = LiBaoController.getInstance():getGoldExchangeList()
    local all_keys = table.keys( all_libao )
    -- utils.dump( all_keys, "all_keys of libao" )
    local with12 = table.findAll( all_libao, function ( cur )
        return not string.isNilOrEmpty( cur.para12 )
    end )

    -- utils.dump( with12, "all libao with para12 is,,," )

    local all_saved_limit_libao = utils.getExtendClass( "limitTimeLibao" ).getAllSavedId()
    self:saveLibaoEndTime(all_saved_limit_libao,true)

    self:tryRequestServerExactlyTimePushLibao()

    -- utils.dump( self.m_all_limit_libao, "all_saved_limit_libao,,," )
    if table.isNilOrEmpty( self.m_all_limit_libao ) then
        return
    end

    local r = {}
    for _,v in ipairs(self.m_all_limit_libao) do
        table.insert(r,v:getLibaoId())
    end
    -- utils.dump( r, "onLibaoReady 11,,2" )

    local gps = self:divideIdsToGroup(r)
    for k1,v1 in pairs(gps) do
        for _,id in ipairs(v1) do
            local v = table.find( self.m_all_limit_libao, function ( cur )
                return cur:getLibaoId() == id
            end )
            -- cclog("onLibaoReady %s",v:isValid())
            if v and v:isValid() then
                self:tryCreateIcon(k1)
                break
            end
        end
    end
end

function LibaoPusherMgr:_isOpen( memKey,serverKey )
    if self[memKey] then
        return self[memKey]
    end

    self[memKey] = CCCommonUtilsForLua:isFunOpenByKey(serverKey)
    return self[memKey]
end

-- 将服务器给一束id 按组分类
function LibaoPusherMgr:divideIdsToGroup( exchangeId_arr )
    local gps = {}
    for _,v in ipairs(exchangeId_arr) do
        local group_name = self:getGroupNameById(v)
        gps[group_name] = gps[group_name] or {}
        table.insert(gps[group_name],v)
    end
    return gps
end

function LibaoPusherMgr:moveToNextLibaoList( tbl,id_arr,event_arr )
    id_arr = id_arr or string.split( tbl.exchangeId or tbl.exchangeIdsStr, ',' )
    event_arr = event_arr or string.split( tbl.eventType, ',' )

    local t_ins = LiBaoController.getInstance()

    local id_arr1 = {}
    local event_ar1 = {}
    local had_move_next = false
    for i=#id_arr,1,-1 do
        local libao_id = id_arr[i]
        local tmp_id_arr = nil
        local tmp_ev_arr = nil
        if not t_ins:getGoldExchangeItemById(libao_id) or not t_ins:tabContainsLibaoId(libao_id) then
            local next_list = t_ins:getNextLibaoList(libao_id)
            if not table.isNilOrEmpty(next_list) then
                had_move_next = true
                tmp_id_arr = next_list
                tmp_ev_arr = {}
                for j=1,#next_list do
                    table.insert(tmp_ev_arr,event_arr[i])
                end
            end
        end
        table.append(id_arr1,tmp_id_arr)
        table.append(event_ar1,tmp_ev_arr)
    end

    if had_move_next then
        table.reverse(id_arr1)
        table.reverse(event_ar1)
        tbl.exchangeId = table.concat(id_arr1,',')
        tbl.eventType = table.concat(event_ar1,',')
    end
end

-- 请求服务整点推送的礼包
function LibaoPusherMgr:tryRequestServerExactlyTimePushLibao(  )
    if not self:isOpenExactlyTimePushFlag() then
        return
    end

    -- cclog("tryRequestServerExactlyTimePushLibao,,,,")
    utils.requestServer( "exchangeshow.ready", nil, nil, function ( tbl )
        if not string.isNilOrEmpty( tbl.exchangeId ) and not string.isNilOrEmpty( tbl.eventType ) then
            self:moveToNextLibaoList(tbl)
            local exchangeId_arr = string.split( tbl.exchangeId, ',' )
            local event_arr = string.split( tbl.eventType, ',' )
            -- local gps = self:divideIdsToGroup(exchangeId_arr)

            assert(#exchangeId_arr == #event_arr,string.format("length not equal of %s against %s",tbl.exchangeId,tbl.eventType))
            -- local new_tbl = {}
            local gps = {}
            for i,v in ipairs(event_arr) do
                gps[v] = gps[v] or {}
                table.insert(gps[v],exchangeId_arr[i])
            end

            -- utils.dump( event_arr, "event_arr ##is,,," )
            -- utils.dump( gps, "gps ##is,,," )
            local ev_unique_arr = {}
            for _,v in ipairs(event_arr) do
                table.insertUnique( ev_unique_arr, v )
            end

            for _,v in ipairs(ev_unique_arr) do
                -- local gn = PushTypeMap[v]
                if gps[v] then
                    -- local t = {exchangeIdsStr=string.join( ',', unpack(gps[v]) ),eventType=v}
                    local t = {exchangeIdsStr=table.concat(gps[v],','),eventType=v}
                    self:handlePushData(t,true)
                end
            end
        end
    end )
end

-- 整点礼包开关
function LibaoPusherMgr:isOpenExactlyTimePushFlag(  )
    return self:_isOpen("m_exactlyTimePushFlag","exchange_show")
end

function LibaoPusherMgr:getData(  )
    return self.m_curData
end

function LibaoPusherMgr:getIconConfig( group_name )
    group_name = group_name or "default"
    local libao_icon_group_cfg = self.m_libao_icon_group_cfg
    if not libao_icon_group_cfg then
        local _iconName = "game.LiBao.LibaoPusher.LibaoPusherIcon"
        local _iconType = 6
        local _order = 10000
        libao_icon_group_cfg = {
            default = {iconNameSub = "game.LiBao.LibaoPusher.AttackCityFailureIcon",
                iconName = _iconName, iconType = _iconType, group_name = "default", order = _order },
            ex_libao1 = {iconNameSub = "game.LiBao.LibaoPusher.ExactlyTimePushIcon",
                iconName = _iconName, iconType = _iconType, group_name = "ex_libao1", order = _order },
            build_lvup = {iconNameSub = "game.LiBao.LibaoPusher.BuildLvlupIcon",
                iconName = _iconName, iconType = _iconType, group_name = "build_lvup", order = _order },
            libao_sg_trigger = {iconNameSub = "game.LiBao.LibaoPusher.SgTriggerIcon",
                iconName = _iconName, iconType = _iconType, group_name = "libao_sg_trigger", order = _order },
            building_completed = {iconNameSub = "game.LiBao.LibaoPusher.BulidCompletedIcon",
                iconName = _iconName, iconType = _iconType, group_name = "building_completed", order = _order },
            sky_lv = {iconNameSub = "game.LiBao.LibaoPusher.SkyLvIcon",
                iconName = _iconName, iconType = _iconType, group_name = "sky_lv", order = _order },
            draw_general = {iconNameSub = "game.LiBao.LibaoPusher.DrawGeneralIcon",
                iconName = _iconName, iconType = _iconType, group_name = "draw_general", order = _order },
            compose_general = {iconNameSub = "game.LiBao.LibaoPusher.ComposeGeneralIcon",
                iconName = _iconName, iconType = _iconType, group_name = "compose_general", order = _order },
            kill_monster_level = {iconNameSub = "game.LiBao.LibaoPusher.KillMonsterLevelIcon",
                iconName = _iconName, iconType = _iconType, group_name = "kill_monster_level", order = _order },
            pvp_fail = {iconNameSub = "game.LiBao.LibaoPusher.PvpFailIcon",
                iconName = _iconName, iconType = _iconType, group_name = "pvp_fail", order = _order },
            fight_super_camp = {iconNameSub = "game.LiBao.LibaoPusher.FightSuperCampIcon",
                iconName = _iconName, iconType = _iconType, group_name = "fight_super_camp", order = _order },
            fight_year_boss = {iconNameSub = "game.LiBao.LibaoPusher.FightYearBossIcon",
                iconName = _iconName, iconType = _iconType, group_name = "fight_year_boss", order = _order },
        }
        self.m_libao_icon_group_cfg = libao_icon_group_cfg
    end
    return libao_icon_group_cfg[group_name]
end

function LibaoPusherMgr:tryCreateIcon( group_name )
    group_name = group_name or "default"
    local iconConfig = self:getIconConfig(group_name)
    if not table.isNilOrEmpty(iconConfig) then
        UiCompoentControoller.getIconEvent():emit({icon_cfg = iconConfig,eventType = "create"})
    else
        self:getCreateIconEvent():emit({gName = group_name})
    end
end

function LibaoPusherMgr:tryShowIcon( isShow,group_name )
    group_name = group_name or "default"
   UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(group_name),eventType = "visibility",
   visible=isShow}) 
end

function LibaoPusherMgr:tryDestroyIcon( group_name )
    group_name = group_name or "default"
   UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(group_name),eventType = "destroy"}) 
end

function LibaoPusherMgr:saveLibaoEndTime( libao_ids,ignoreUpdate )
    ---- utils.dump( libao_ids, string.format( "saveLibaoEndTime libao_ids,,, %s" ,  tostring( ignoreUpdate )))
    if table.isNilOrEmpty( libao_ids ) then
        return
    end
    self.m_all_limit_libao = self.m_all_limit_libao or {}
    for _,v in ipairs(libao_ids) do
        local tf = table.find( self.m_all_limit_libao, function ( cur )
            return cur:getLibaoId() == v
        end )

        if not tf then
            local t_libao = utils.getExtendClass( "limitTimeLibao" ):create(v,ignoreUpdate)
            table.insert(self.m_all_limit_libao,t_libao)
        else
            if not ignoreUpdate then
                tf:updateEndTimeStamp()
            end
        end
    end
end

function LibaoPusherMgr:getGroupShortestEndTime( group_name )
    group_name = group_name or "default"
    local group_libaos = self:getGroupLibao(group_name)

    local r = {}
    for _,v in ipairs(group_libaos) do
        local tf = table.find( self.m_all_limit_libao, function ( cur )
            return cur:getLibaoId() == v.id
        end )
        if tf and tf:isValid() then
            table.insertWithSort(r,tf:getLastSavedTime(),function ( f,s )
                return tonumber(f) < tonumber(s)
            end)
        end
    end
    return not table.isNilOrEmpty( r ) and r[1] or nil
end

function LibaoPusherMgr:getSavedTime( libao_id )
    if table.isNilOrEmpty(self.m_all_limit_libao) then
        return 0
    end
    local tf = table.find( self.m_all_limit_libao, function ( cur )
        return cur:getLibaoId() == libao_id
    end )

    if tf and tf:isValid() then
        return tonumber(tf:getLastSavedTime())
    end

    return 0
end

function LibaoPusherMgr:getCrossServerFlag(  )
    return false
end

function LibaoPusherMgr:getInGuideStepFlag(  )
    return false
end

function LibaoPusherMgr:getAccountLockFlag(  )
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local flag = playerInfo:getProperty("AccountLocked") == 1
    return flag
end

function LibaoPusherMgr:handlePushData( tbl, from_request )

    local id_arr = nil
    -- save libao cd even in cross server
    if not string.isNilOrEmpty( tbl.exchangeIdsStr ) then
        if not from_request then
            self:moveToNextLibaoList(tbl)
        end

        id_arr = string.split( tbl.exchangeIdsStr, ',' )
        self:saveLibaoEndTime(id_arr)

        local t_ins = LiBaoController.getInstance()

        for i=#id_arr,1,-1 do
            if not t_ins:getGoldExchangeItemById(id_arr[i]) and not t_ins:tabContainsLibaoId(id_arr[i]) then
                table.remove(id_arr)
            end
        end
    end

    -- no libao data return
    if table.isNilOrEmpty( id_arr ) then
        return
    end

    -- not pop view in cross server
    if self:getCrossServerFlag() then
        return
    end

    -- not pop view in guide state
    if self:getInGuideStepFlag() then
        return
    end

    -- not pop view in account lock state
    if self:getAccountLockFlag() then
        return
    end

    local eventType = tbl.eventType
    local type_key = PushTypeMap[eventType] or "default"
    local t_handler = PushHandler[type_key]
    if t_handler then
        if not string.isNilOrEmpty( tbl.exchangeIdsStr ) and not table.isNilOrEmpty( id_arr ) then
            self:tryRecordLibaoId(id_arr)
            self[string.format("m_%s_data",type_key)] = tbl
            t_handler(self,id_arr)

            if self:getGroupShortestEndTime(type_key) then
                self:tryCreateIcon(type_key)
            end
        end
    end
end

function LibaoPusherMgr:tryRecordLibaoId( id_arr )
    self.m_rec_id_arr = self.m_rec_id_arr or {}
    local id_no_see = {}
    for _,v in ipairs(id_arr or {}) do
        if not table.contains( self.m_rec_id_arr, v ) then
            table.insert(id_no_see,v)
            table.insert(self.m_rec_id_arr,v)
        end
    end

    if not table.isNilOrEmpty( id_no_see ) then
        local id_no_see_str = table.concat( id_no_see, ";" )
        utils.requestServer( 'exchangeshow.confirmshow', {{"confirmIds",CCString:create(id_no_see_str)}} )
    end
end

function LibaoPusherMgr:showPushView( group_name )
    if self:getCrossServerFlag() then
        return
    end

    group_name = group_name or "default"
    local group_libao = self:getGroupLibao(group_name)
    if not table.isNilOrEmpty( group_libao ) then
        local ids = table.filterKey( group_libao, 'id' )
        local _ = PushHandler[group_name] and PushHandler[group_name](self,ids,"fromIcon")
    end
end

function LibaoPusherMgr:getGroupData( group_name )
    group_name = group_name or "default"
    local group_key = string.format("m_%s_data",group_name)
    local td = self[group_key]
    return td
end

function LibaoPusherMgr:getGroupLibao( group_name )
    group_name = group_name or "default"
    local td = self:getGroupData(group_name)
    ---- utils.dump( td, "getGroupLibao hh,,," )
    return self:getLibaos(td and td.exchangeIdsStr or utils.getExtendClass( "limitTimeLibao" ).getAllSavedId())
end

function LibaoPusherMgr:tellLibaoIsValid( libaoId )
    local findInfo = table.find( self.m_all_limit_libao, function ( cur )
        return cur:getLibaoId() == libaoId
    end )

    return findInfo and findInfo:isValid()
end

function LibaoPusherMgr:getLibaos( exchangeIdsStr )
    local id_arr
    if type(exchangeIdsStr) == "string" then
        if string.isNilOrEmpty( exchangeIdsStr ) then
            return {}
        end

        id_arr = string.split(exchangeIdsStr,',')
    elseif type(exchangeIdsStr) == "table" then
        id_arr = exchangeIdsStr
    else
        return {}
    end

    ---- utils.dump( exchangeIdsStr, "LibaoPusherMgr:getLibaos,,,," )

    local list = LiBaoController.getInstance():getGoldExchangeList()

    local r = {}
    for _,v in ipairs(id_arr or {}) do
        if list[v] and self:tellLibaoIsValid(v) then
            table.insert(r,list[v])
        end
    end

    ---- utils.dump( r, "getLibaos here,,," )
    return r
end

function LibaoPusherMgr:isCanSeeLibao( group_name )
    local td = self:getGroupData(group_name)
    return not table.isNilOrEmpty( td )
end

-- {"eventType":"1","exchangeId":"762624"}
function LibaoPusherMgr:getLocalData(  )
    local localData = self.m_localData
    if not localData then
        localData = CCCommonUtilsForLua:getGroupByKey("libao_pusher")
        self.m_localData = localData
    end

    -- utils.dump( self.m_localData, "self.m_localData here is,,,," )

    local libaoId2GroupMap = self.m_libaoId2GroupMap
    if not libaoId2GroupMap then
        libaoId2GroupMap = {}
        for _,v in pairs(localData) do
            local s_arr = string.split( v.libao_id, ';' )
            for _,id in ipairs(s_arr) do
                libaoId2GroupMap[id] = {event_type=v.event_type,group_name=PushTypeMap[v.event_type]}
            end
        end
        self.m_libaoId2GroupMap = libaoId2GroupMap
    end
    return libaoId2GroupMap
end

function LibaoPusherMgr:getGroupNameById( libaoId )
    local ld = self:getLocalData()
    local eInfo = ld[libaoId]
    return eInfo and eInfo.group_name or "ex_libao1", eInfo or {event_type='1',group_name=PushTypeMap['1']}
end

PushHandler["default"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"default")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["build_lvup"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"build_lvup")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["ex_libao1"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"ex_libao1")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["libao_sg_trigger"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"libao_sg_trigger")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["ft_lucky_draw"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"ft_lucky_draw")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["building_completed"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"building_completed")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["sky_lv"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"sky_lv")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["draw_general"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"draw_general")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["compose_general"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"compose_general")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["kill_monster_level"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"kill_monster_level")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["pvp_fail"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"pvp_fail")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["fight_super_camp"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"fight_super_camp")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

PushHandler["fight_year_boss"] = function ( self,libao_id_arr,from )
    local tView = Drequire("game.LiBao.LibaoPusher.LibaoPusherView"):create(libao_id_arr,from,"fight_year_boss")
    if tView then
        PopupViewController:addPopupView(tView)
        tView:adjustModelLayer()
    end
end

return LibaoPusherMgr
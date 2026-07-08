--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           管理器                                             *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local ArkhamFactoryController = class("ArkhamFactoryController")

function ArkhamFactoryController:ctor()
    self.roomViewFactory = Drequire("game.ArkhamFactory.RoomView.RoomViewFactory").new()
    gNotifierCenter:listen(Events.ReqUpdateAreaEffect, self.ReqUpdateAreaEffect, self)
    gNotifierCenter:listen(Events.ReqUpdateAreaEffectWitchCallback, self.ReqUpdateAreaEffectWitchCallback, self)
end

function ArkhamFactoryController:purge(  )
	gNotifierCenter:ignore(Events.ReqUpdateAreaEffect, self.ReqUpdateAreaEffect, self)
    gNotifierCenter:ignore(Events.ReqUpdateAreaEffectWitchCallback, self.ReqUpdateAreaEffectWitchCallback, self)
end

--[[********************************************************************************************
 * isOpen -- 功能是否打开                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:isOpen()
    return not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("arkham_factory")
end

--[[********************************************************************************************
 * getRoomWidth -- 获取一个房间的布局宽度                                                          *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getRoomWidth()
    if self.roomWidth == nil then 
        self.roomWidth = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "ArkhamAlchemyExperimentalFactory","room_width")) or 275;
        ----dump(self.roomWidth, "房间宽度")
    end
    return self.roomWidth
end

--[[********************************************************************************************
 * getRoomHeight -- 获取一个房间的布局高度                                                         *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getRoomHeight()
    if self.roomHeight == nil then 
        self.roomHeight = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "ArkhamAlchemyExperimentalFactory","room_height")) or 275;
    end
    return self.roomHeight
end

--[[********************************************************************************************
 * getRoomHorizontalSpacing -- 获取一个房间的布局横向间隔                                          *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getRoomHorizontalSpacing()
    if self.roomHorizontalSpacing == nil then 
        self.roomHorizontalSpacing = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "ArkhamAlchemyExperimentalFactory","room_horizontal_spacing")) or 300;
    end
    return self.roomHorizontalSpacing
end

--[[********************************************************************************************
 * getRoomVerticalSpacing -- 获取一个房间的布局纵向间隔                                             *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getRoomVerticalSpacing()
    if self.roomVerticalSpacing == nil then 
        self.roomVerticalSpacing = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "ArkhamAlchemyExperimentalFactory","room_vertical_spacing")) or 300;
    end
    return self.roomVerticalSpacing
end

--[[********************************************************************************************
 * getRoomMapHeight -- 房间地图 界面，房间地图 滑动窗口 的高度                                       *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getRoomMapHeight()
    if self.roomMapHeight == nil then 
        self.roomMapHeight = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "ArkhamAlchemyExperimentalFactory","room_map_height")) or 800;
    end
    return self.roomMapHeight
end

--[[********************************************************************************************
 * getAreaMapBorder -- 区域地图的边框宽度                                                         *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getAreaMapBorder()
    if self.areaMapBorder == nil then 
        self.areaMapBorder = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "ArkhamAlchemyExperimentalFactory","area_map_border")) or 50;
    end
    return self.areaMapBorder
end

--[[********************************************************************************************
 * getRoomIconMaxSize -- 获取房间icon最大尺寸                                                     *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getRoomIconMaxSize()
    if self.roomIconMaxSize == nil then 
        self.roomIconMaxSize = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "ArkhamAlchemyExperimentalFactory","room_icon_max_size")) or 150;
    end
    return self.roomIconMaxSize
end

--[[********************************************************************************************
 * getAllAreaConfig -- 获取所有区域配置                                                           *
 *                     此处获得并非完整配置文件                                                    *
 *                     会根据区域的 online 和 test 字段以及当前服务器类型进行过滤                      *
 *                     online 线上服开启                                                         *
 *                     test 测试服开启                                                           *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getAllAreaConfig()
    if self.areasConfig ~= nil then return self.areasConfig end
    local config = luaXmlController:getGroupByKey("luaxml_arkham_area")
    local isTestServer = utils.isTestServer()
    self.areasConfig = {}
    for _, v in pairs(config) do
        if isTestServer then
            --测试服
            if v.test == "1" then 
                table.insert(self.areasConfig, v)
            end
        else
            --线上服
            if v.online == "1" then 
                table.insert(self.areasConfig, v)
            end
        end
    end
    return self.areasConfig
end

--[[********************************************************************************************
 * findAreaConfigById -- 根据id值查找区域配置信息                                                  *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       id : 区域id                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:findAreaConfigById(id)
    local config = luaXmlController:getGroupByKey("luaxml_arkham_area")
    return config[id]
end

--[[********************************************************************************************
 * findAreaLevelConfigById -- 根据区域id值 查找区域 升级配置信息                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       id : 区域id                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:findAreaLevelConfigById(id)
    local areaConfig = self:findAreaConfigById(id)
    if areaConfig == nil then 
        return {}
    end

    local groupLevelId = areaConfig.attr_group
    local config = luaXmlController:getGroupByKey("luaxml_arkham_area_level")
    local rel = {}
    for _, v in pairs(config) do
        if v.group == groupLevelId then 
            table.insert(rel, v)
        end
    end
    return rel
end

--[[********************************************************************************************
 * findAreaLevelConfigById -- 根据区域id值 和等级 查找区域 单条 升级配置信息                          *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       id    : 区域id                                                                         *
 *       level : 要查找的等级                                                                    *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:findAreaLevelConfigByIdAndLevel(id, level)
    local areaConfig = self:findAreaConfigById(id)
    if areaConfig == nil then 
        return nil
    end

    local groupLevelId = areaConfig.attr_group
    local config = luaXmlController:getGroupByKey("luaxml_arkham_area_level")
    for _, v in pairs(config) do
        if v.group == groupLevelId and v.area_level == tostring(level) then 
            return v
        end
    end

    return nil
end

--[[********************************************************************************************
 * findRoomsConfigByAreaId -- 根据areaId获取对应房间列表数据                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       areaId : 房间的 areaId 字段                                                             *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:findRoomsConfigByAreaId(areaId)
    local rel = {}
    local config = luaXmlController:getGroupByKey("luaxml_arkham_room")
    for _, v in pairs(config) do
        if areaId == v.areaId then 
            table.insert(rel, v)
        end
    end
    return rel
end

--[[********************************************************************************************
 * findRoomConfigById -- 根据id值查找房间配置信息                                                  *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       id : 房间id                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:findRoomConfigById(id)
    local config = luaXmlController:getGroupByKey("luaxml_arkham_room")
    return config[id]
end

--[[********************************************************************************************
 * findRoomLevelConfigByGroupId -- 根据groupId值查找房间升级配置信息                               *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       groupId : 房间配置中的 upgrade_group 字段                                                *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:findRoomLevelConfigByGroupId(groupId)
    local rel = {}
    local config = luaXmlController:getGroupByKey("luaxml_arkham_room_level")
    for _, v in pairs(config) do
        if groupId == v.group then 
            table.insert(rel, v)
        end
    end
    return rel
end

--[[********************************************************************************************
 * findRoomConfigById -- 根据id值查找房间 连接 配置信息                                            *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       id : 房间id                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:findRoomLinkConfigById(id)
    local config = luaXmlController:getGroupByKey("luaxml_arkham_room_mapping")
    return config[id]
end

--[[********************************************************************************************
 * findFacilityConfigById -- 根据id值查找 设施 配置信息                                            *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       id : 设施id                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:findFacilityConfigById(id)
    local config = luaXmlController:getGroupByKey("luaxml_arkham_facility")
    return config[id]
end

--[[********************************************************************************************
 * findFacilityLevelConfigByGroup -- 根据 设施升级组id 查找 设施 升级 配置信息                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       groupId : 设施 升级组id                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:findFacilityLevelConfigByGroup(groupId)
    local rel = {}
    local config = luaXmlController:getGroupByKey("luaxml_arkham_facility_level")
    for _, v in pairs(config) do
        if groupId == v.group then 
            table.insert(rel, v)
        end
    end
    return rel
end

--[[********************************************************************************************
 * open -- 打开 阿卡姆炼金实验工厂                                                                 *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:open()
    if self:checkRes() then 
        self:enterAreaList()
    end
end

--[[********************************************************************************************
 * getSpriteRes -- 根据资源名称获取一个sprite                                                     *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       name : 图片资源名称，不带.png 后缀名                                                      *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getSpriteRes(name)
    return CCLoadSprite:call("createSprite", name .. ".png")
end

function ArkhamFactoryController:checkRes()
    if  DynamicResourceController2:call("checkDynamicResource", "ArkhamFactory_face") == false then 
        CCLoadSprite:call("loadDynamicResourceByName", "ArkhamFactory_face")
        --提示资源下载中
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
        return false
    end

    --资源的md5下载完成，开始加载里面的不同 plist
    --未来如果大区域列表也需要分组显示，可以在这里添加对应逻辑
    CCLoadSprite:call("loadDynamicResourceByName", "ArkhamFactory_Common_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ArkhamFactory_Area_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ArkhamFactory_Area_face2")
    CCLoadSprite:call("loadDynamicResourceByName", "ArkhamFactory_Icons_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ArkhamFactory_Icons_face2")
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    return true
end

--[[********************************************************************************************
 * enterAreaList -- 进入到区域列表, 会打开区域列表界面                                              *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:enterAreaList()
    local function callback(areaArr)
        self:openAreaListView(areaArr)
    end
    self:reqAllAreaListData(callback)
end

--[[********************************************************************************************
 * enterRoomMap -- 进入到指定区域的房间 ，会打开 roomMap 界面                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       areaId : 区域id                                                                        *
 *       roomId : 房间id                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:enterRoomMap(areaId, roomId)
    --如果当前跳转的房间地图和上一次不一样，那么需要关闭已经存在的roomMapView
    --修改为 只要执行了进入区域操作，上次的区域面板必须关闭，再打开一个新的
    local needClose = true

    -- if self.curEnterAreaId ~= areaId then
    --     self.curEnterAreaId = areaId
    --     needClose = true
    -- end
    gNotifierCenter:trigger(Events.OnEnterRoomMapBefore)

    local function callback(areaId, netData)
        --这里需要针对进入的roomId做一次处理，查看进入的房间是否解锁，如果未解锁则发送解锁请求
        if netData.roomArr then 
            local enterRoomUnlock = false
            for _, v in pairs(netData.roomArr) do
                if v.roomId == roomId then 
                    enterRoomUnlock = true
                end
            end
            --当进入的房间尚未解锁时，需要先解锁，然后再进入到房间map
            --需求修改，不自动解锁，玩家自己手动解锁
            -- if not enterRoomUnlock then 
            --     local function roomCallback(roomId, roomNetData)
            --         table.insert(netData.roomArr, roomNetData.room)
            --         self:openRoomMapView(needClose, areaId, roomId, netData)
            --     end
            --     self:reqRoomUnLock(roomId, roomCallback)
            -- else
            --     self:openRoomMapView(needClose, areaId, roomId, netData)
            -- end
            self:openRoomMapView(needClose, areaId, roomId, netData)
        end
    end
    self:reqAreaViewData(areaId, callback)
end

--[[********************************************************************************************
 * enterArea -- 进入到指定区域，会打开 roomMap 界面                                                *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       id : 区域id                                                                            *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:enterRoomMapWithAreaId(areaId)
    local config = self:findAreaConfigById(areaId)
    if config == nil then return end
    self:enterRoomMap( areaId, config.start_room )
end

--[[********************************************************************************************
 * enterRoomMapWithId -- 根据roomId 进入到指定区域的房间 ，会打开 roomMap 界面                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       roomId : 房间id                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:enterRoomMapWithRoomId(roomId)
    local config = self:findRoomConfigById(roomId)
    if config == nil then return end
    self:enterRoomMap(config.group, roomId)
end


--[[********************************************************************************************
 * enterRoom -- 进入到指定的房间 ，会打开 room 界面                                                *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       areaId : 区域id                                                                        *
 *       roomId : 房间id                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:enterRoom(roomId)
    local function callback(roomId, netData)
        self:openRoomView(roomId, netData)
    end
    self:reqRoomViewData(roomId, callback)
end

--[[********************************************************************************************
 * getAreaLevelById -- 获取指定区域的区域等级                                                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       areaId : 区域id                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getAreaLevelById(aredId)
    if self.areaLevelData ~= nil and self.areaLevelData[aredId] ~= nil then 
        return self.areaLevelData[aredId]
    end
    return 0
end

--[[********************************************************************************************
 * setAreaLevelData -- 设置指定区域的区域等级                                                      *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       areaId : 区域id                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:setAreaLevelData(areaId, level)
    if self.areaLevelData == nil then 
        self.areaLevelData = {}
    end

    self.areaLevelData[areaId] = level
end

function ArkhamFactoryController:setLightAreaData(data)
    if self.areaData == nil then 
        self.areaData = {}
    end
    
    if data.guideRoomStatus and data.guideRoomStatus ~= "" then
        if self.areaData[data.areaId] == nil then
            self.areaData[data.areaId] = {}
        end
        local guideRoomStatus = string.split(data.guideRoomStatus, "|")
        for index, value in ipairs(guideRoomStatus) do
            local roomData = string.split(value, ";")
            table.insert(self.areaData[data.areaId], roomData)
        end
    end
end

--[[********************************************************************************************
 * checkAreaIsUnLock -- 获取指定区域的区域是否解锁                                                 *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       areaId : 区域id                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:checkAreaIsUnLock(areaId)
    if self.areaLevelData == nil or self.areaLevelData[areaId] == nil then 
        return false
    end
    
    local UnlockController = require("unlock_system.UnlockController")

    local condStr = luaXmlController:getPropByIdGroup("luaxml_arkham_area",  tostring(areaId), "unlock_condition")
    if not condStr or condStr == "" then
        return true
    end
    local passed = UnlockController.getInstance():checkWithDetail({
        feature_key = "arkham_area_" .. tostring(areaId),
        scatter_spec_detail = condStr,
    })
    return  passed
end

-------------------------------------------------------------------------------------------------
------------------------------------------ net --------------------------------------------------
-------------------------------------------------------------------------------------------------

--[[********************************************************************************************
 * reqAllAreaListData -- 查看所有区域 网络请求                                                    *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       callback : 回调函数                                                                    *
 *                                                                                             *
 * 返回数据:                                                                                    *
 *        areaArr:[{                                                                           *
 *                  uid	        String	玩家id                                                  *
 *                  areaId	    String	配置ID                                                  *
 *                  enterRoom	String	进入房间id                                               *
 *                 }]                                                                          *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:reqAllAreaListData(callback)
    utils.requestServer("arkham_factory.all_area",
        nil, nil, function ( tbl )
            ----dump(tbl, "区域列表")
            --此处要将所有的区域等级数据存起来
            if tbl.areaArr ~= nil then 
                self.areaData = {}  -- 初始化
                for _, v in pairs(tbl.areaArr) do
                    self:setAreaLevelData(v.areaId, v.level)
                    self:setLightAreaData(v)
                end
            end
            if callback ~= nil then 
                callback(tbl.areaArr)
            end
    end)
end

--[[********************************************************************************************
 * reqAreaViewData -- 查看区域内容 网络请求                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       areaId   : 区域id                                                                     *
 *       callback : 回调函数                                                                    *
 *                                                                                             *
 * 返回数据:                                                                                    *
 *        roomArr	    room	房间列表                                                        *
 *        ARKHAM_EFFECT	obj  	作用号列表 effectId value                                       *
 *                                                                                             *
 *        room:[{                                                                              *
 *                  uid	        String	玩家id                                                  *
 *                  roomId	    String	配置ID                                                  *
 *                  level       int	等级                                                        *
 *                  unlocked	int	是否解锁 0未解锁 1已解锁                                       *
 *                 }]                                                                          *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:reqAreaViewData(areaId, callback)
    ----dump(areaId, "arkham_factory.area_view 传递的数据")
    utils.requestServer("arkham_factory.area_view",
        {{"areaId",CCString:create(areaId)}}, nil, function ( tbl )
            ----dump(tbl, "查看区域内容")
            if callback ~= nil then 
                callback(areaId, tbl)
            end
    end)
end

--[[********************************************************************************************
 * reqRoomViewData -- 查看房间内容 网络请求                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       roomId   : 房间id                                                                     *
 *       callback : 回调函数                                                                    *
 *                                                                                             *
 * 返回数据:                                                                                    *
 *        roomArr	    room	    房间列表                                                    *
 *        facilityArr	facility	设置列表                                                    *
 *                                                                                             *
 *        room:[{                                                                              *
 *                  uid	        String	玩家id                                                  *
 *                  roomId	    String	配置ID                                                  *
 *                  level       int	等级                                                        *
 *                  unlocked	int	是否解锁 0未解锁 1已解锁                                       *
 *                 }]                                                                          *
 *                                                                                             *
 *        facility:[{                                                                          *
 *                  uid	        String	玩家id                                                  *
 *                  facilityId	String	配置ID                                                  *
 *                  level       int	等级                                                        *
 *                  unlocked	int	是否解锁 0未解锁 1已解锁                                       *
 *                 }]                                                                          *
 *                                                                                             *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:reqRoomViewData(roomId, callback)
    utils.requestServer("arkham_factory.room_view",
        {{"roomId",CCString:create(roomId)}}, nil, function ( tbl )
            ----dump(tbl, "查看房间内容")
            if self.roomNetData == nil then 
                self.roomNetData = {}
            end
            self.roomNetData[roomId] = tbl
            if callback ~= nil then 
                callback(roomId, tbl)
            end
    end)
end

--[[********************************************************************************************
 * reqRoomUnLock -- 房间解锁 网络请求                                                             *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       roomId   : 房间id                                                                     *
 *       callback : 回调函数                                                                    *
 *                                                                                             *
 * 返回数据:                                                                                    *
 *        room	        room	房间数据单元                                                     *
 *        rewardArr	    array	奖励内容                                                        *
 *        facilityArr	array	解锁的设施                                                      *
 *                                                                                             *
 *        room:{                                                                               *
 *                  uid	        String	玩家id                                                  *
 *                  roomId	    String	配置ID                                                  *
 *                  level       int	等级                                                        *
 *                  unlocked	int	是否解锁 0未解锁 1已解锁                                       *
 *                 }                                                                           *
 *                                                                                             *
 *        rewardArr: createTableFlyReward(rewardArr)                                           *
 *                                                                                             *
 *        facilityArr:[{                                                                       *
 *                  uid	        String	玩家id                                                  *
 *                  facilityId	String	配置ID                                                  *
 *                  level       int	等级                                                        *
 *                  unlocked	int	是否解锁 0未解锁 1已解锁                                       *
 *                 }]                                                                          *
 *                                                                                             *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:reqRoomUnLock(roomId, succCallback, failCallback)
    utils.requestServer("arkham_factory.room_unlock",
    {{"roomId",CCString:create(roomId)}}, nil, function ( tbl )
        ----dump(tbl, "房间解锁 成功")
        local roomConfig = self:findRoomConfigById(roomId)
        --房间解锁时，所在的区域也要通知解锁
        --服务器会自动处理，但不会下发任何区域解锁通知
        if roomConfig ~= nil then 
            if tbl.room and self.areaData[roomConfig.areaId] then
                local areaData = self.areaData[roomConfig.areaId]
                for index, value in ipairs(areaData) do
                    if value[1] == tbl.room.roomId then
                        value[2] = tbl.room.unlocked -- 刷新房间解锁状态
                        break
                    end
                end
            end
            gNotifierCenter:trigger(Events.OnAreaUnLock, roomConfig.areaId)
            gNotifierCenter:trigger(Events.ReqUpdateAreaEffect, roomConfig.areaId)
        end
        if succCallback ~= nil then 
            succCallback(roomId, tbl)
        end
        --等打succCallback执行完成(开了房间场景)，再发送更新消息
        local function showRewardAnim()
            if tbl.rewardArr then
                createTableFlyReward(tbl.rewardArr)
            end
        end

        ArkhamFactoryController:playUnLockSuccAnim(roomId, showRewardAnim)

        if tbl.room then
            gNotifierCenter:trigger(Events.OnRoomUnLock, tbl.room)
        end
        if tbl.facilityArr then
            local facilityData = {}
            facilityData.roomId = tbl.room.roomId
            facilityData.facilityArr = tbl.facilityArr
            gNotifierCenter:trigger(Events.OnFacilityUnlock, facilityData)
        end
        
    end, false, nil, function ( tbl )
        ----dump(tbl, "房间解锁 失败")
        --不一定解锁成功，此处要对 解锁失败 进行处理
        --有一种错误，room 中的id 和当前传 的id不一致，以服务器的为准。
        --要使用对应 类型 的错误处理器 否则lockModule处理错误信息可能失败
        if (tbl.room ~= nil and tbl.room.roomId ~= roomId) or failCallback == nil then 
            local errorRoomConfig = self:findRoomConfigById(tbl.room.roomId)
            local locker = Drequire("game.ArkhamFactory.RoomLockModule.RoomLockModuleFactory").new():createLockModuleWithConfig(errorRoomConfig)
            locker:OnUnLockFailed(tbl)
        else
            failCallback(tbl)
        end
    end)
end

--[[********************************************************************************************
 * reqRoomLevelUp -- 房间升级 网络请求                                                           *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       roomId   : 房间id                                                                     *
 *       callback : 回调函数                                                                    *
 *                                                                                             *
 * 返回数据:                                                                                    *
 *        room	        room	房间数据单元                                                     *
 *                                                                                             *
 *        room:{                                                                               *
 *                  uid	        String	玩家id                                                  *
 *                  roomId	    String	配置ID                                                  *
 *                  level       int	等级                                                        *
 *                  unlocked	int	是否解锁 0未解锁 1已解锁                                       *
 *                 }                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:reqRoomLevelUp(roomId, callBackSuccess, callBackFail)
    utils.requestServer("arkham_factory.room_level_up",
    {{"roomId",CCString:create(roomId)}}, nil, function ( tbl )
        ----dump(tbl, "房间升级")
        local roomConfig = self:findRoomConfigById(roomId)
        if roomConfig ~= nil then 
            -- gNotifierCenter:trigger(Events.OnRoomUpgrade, tbl)
            gNotifierCenter:trigger(Events.ReqUpdateAreaEffectWitchCallback, roomConfig.areaId, function ()
                gNotifierCenter:trigger(Events.OnRoomUpgrade, tbl)
            end)
        end
        if callBackSuccess ~= nil then 
            callBackSuccess(roomId, tbl)
        end
    end,
    false,
    function ( tbl )
        if callBackFail ~= nil then 
            callBackFail()
        end
    end)
end

--[[********************************************************************************************
 * reqFacilityLevelUp -- 设施升级 网络请求                                                       *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       roomId       : 房间id                                                                 *
 *       facilityId   : 设施id                                                                 *
 *       callback : 回调函数                                                                    *
 *                                                                                             *
 * 返回数据:                                                                                    *
 *        facility	facility	设施数据单元                                                     *
 *                                                                                             *
 *        facility:{                                                                           *
 *                  uid	        String	玩家id                                                  *
 *                  facilityId	String	配置ID                                                  *
 *                  level       int	等级                                                        *
 *                  unlocked	int	是否解锁 0未解锁 1已解锁                                       *
 *                 }                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:reqFacilityLevelUp(roomId, facilityId, callback)
    utils.requestServer("arkham_factory.facility_level_up",
    {{"facilityId",CCString:create(facilityId)}}, nil, function ( tbl )
        ----dump(tbl, "设施升级")
        local roomConfig = self:findRoomConfigById(roomId)
        if roomConfig ~= nil then 
            gNotifierCenter:trigger(Events.ReqUpdateAreaEffectWitchCallback, roomConfig.areaId, function ()
                if callback ~= nil then 
                    callback(roomId, facilityId, tbl)
                end
            end)
        end
    end)
end

--[[********************************************************************************************
 * ReqUpdateAreaEffect -- 查看区域作用号 网络请求                                                  *
 *                        以下行为发生时，会触发该请求，并将结果作为消息体发送                          *
 *                        房间升级 房间解锁 设施升级                                               *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       areaId   : 区域id                                                                     *
 *                                                                                             *
 * 返回数据:                                                                                    *
 *        resourceArr	    resource	资源列表                                                *
 *        areaEffect	    obj	区域作用号列表 effectId value                                    *
 *        facilityEffect	obj	设施作用号列表 effectId value                                    *
 *                                                                                             *
 *        resource {                                                                           *
 *                 resourceType	    int	    资源类型                                            *
 *                 resourceValue	long	资源数量                                            *
 *                 resourceLimit	long	资源储量上限                                         *
 *                 }                                                                           *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:ReqUpdateAreaEffect(areaId)
    utils.requestServer("arkham_factory.area_other",
        {{"areaId",CCString:create(areaId)}}, nil, function ( tbl )
            --dump(tbl, "查看区域作用号")
            local data          = {}
            data.areaId         = areaId
            data.areaEffect     = tbl.areaEffect
            data.facilityEffect = tbl.facilityEffect
            self.resources      = tbl.resourceArr
            --更新一下区域的level
            if tbl.area ~= nil then 
                self:setAreaLevelData(tbl.area.areaId, tbl.area.level)
            end
            gNotifierCenter:trigger(Events.UpdateAreaEffect, data)
    end)
end

function ArkhamFactoryController:ReqUpdateAreaEffectWitchCallback(areaId, callBack)
    utils.requestServer("arkham_factory.area_other",
        {{"areaId",CCString:create(areaId)}}, nil, function ( tbl )
            --dump(tbl, "查看区域作用号")
            local data          = {}
            data.areaId         = areaId
            data.areaEffect     = tbl.areaEffect
            data.facilityEffect = tbl.facilityEffect
            self.resources      = tbl.resourceArr
            --更新一下区域的level
            if tbl.area ~= nil then 
                self:setAreaLevelData(tbl.area.areaId, tbl.area.level)
            end
            gNotifierCenter:trigger(Events.UpdateAreaEffect, data)
            if callBack then
                callBack()
            end
    end)
end


function ArkhamFactoryController:onResourceChange(data)
    if self.resources == nil then 
        self.resources = {}
    end

    for _, v in pairs(self.resources) do
        if v.resourceType == data.resourceType then
            v.resourceValue = data.resourceValue
        end
    end

    CCSafeNotificationCenter:postNotification("ArkhanResourceChange") 
end







-------------------------------------------------------------------------------------------------
------------------------------------------ View -------------------------------------------------
-------------------------------------------------------------------------------------------------

function ArkhamFactoryController:playUnLockSuccAnim(roomId, callback)
    local config = ArkhamFactoryController:findRoomConfigById(roomId)
    if config == nil then 
        if callback then 
            callback()
        end
        return
    end

    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_WORLD_UI)
    if layer == nil then 
        if callback then 
            callback()
        end
        return
    end

    if config.lock_module == "4" then
        if callback then 
            callback()
        end
        return
    end

    local atlas = ""
    local json = ""
    local animName = "animation"

    if config.lock_module == "0" or config.lock_module == "1" then
        atlas = "sk_akamu_fangdajing.atlas"
        json = "akamu_fangdajing.json"
        animName = "search"
    end

    if config.lock_module == "2" then
        atlas = "sk_akamu_sikai.atlas"
        json = "akamu_sikai.json"
        animName = "animation"
    end

    if config.lock_module == "3" or config.lock_module == "5" then
        atlas = "sk_akamu_suo.atlas"
        json = "akamu_suo.json"
        animName = "animation"
    end

    local winsize = cc.Director:getInstance():getIFWinSize()
    local x = winsize.width/2
    local y = winsize.height/2
    self.ani = utils.createSpineAnimation(atlas, json)
    self.callBack = callback
    if  self.ani then
        self.ani:setPosition(ccp(x, y))
        layer:addChild( self.ani )
        local function animationCallBack(event)
            self.ani:removeFromParent()
            self.ani = nil
            if callback then 
                callback()
            end
            -- 解锁完成，关闭解锁界面
            gNotifierCenter:trigger(Events.OnUnlockRoomMapAfter, roomId)
        end
        self.ani:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
        self.ani:setAnimation(0, animName, false)
    else
        if callback then 
            callback()
        end
    end

end

function ArkhamFactoryController:removeUnlockAnim()
    -- if self.ani and self.isPlayAnim then
    --     self.ani:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
    --     self.ani:removeFromParent()
    --     self.ani = nil
    --     if self.callBack then
    --         self.callBack()
    --     end 
    --     self.isPlayAnim = false
    --     gNotifierCenter:trigger(Events.OnUnlockRoomMapAfter) 
    -- end
end

--[[********************************************************************************************
 * getResourceDataByAreaId -- 根据区域id，获取当前区域所需的资源，并返回真实用户资源数据                *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       areaId : 区域id                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getResourceDataByAreaId(areaId)
    if self.resources == nil then 
        return nil
    end

    local config = self:findAreaConfigById(areaId)
    if config == nil or config.area_resource == nil then 
        return nil
    end

    local rel = {}
    local types = string.split( config.area_resource, ";" )
    for _, v in pairs(self.resources) do
        local has = false
        for _, t in pairs(types) do
            if t == v.resourceType then 
                has = true
            end
        end
        if has then 
            table.insert(rel, v)
        end
    end

    if #rel <=0 then 
        return nil
    end

    return rel
end

-- 资源使用界面显示资源的顺序
function ArkhamFactoryController:getAreaResourceOrder(areaId,typeArr)
    local config = self:findAreaConfigById(areaId)
    if config == nil or config.area_resource == nil then 
        return nil
    end

    local types = string.split( config.area_resource, ";" )
    local sortedTypeArr = {}
    for _, type in ipairs(types) do
        for _, arrType in ipairs(typeArr) do
            if type == arrType then
                table.insert(sortedTypeArr, arrType)
                break
            end
        end
    end
    return sortedTypeArr
end

-- 房间界面显示资源的顺序
function ArkhamFactoryController:getRoomResourceOrder(areaId,array)
    local config = self:findAreaConfigById(areaId)
    if config == nil or config.area_resource == nil then 
        return nil
    end

    local types = string.split( config.area_resource, ";" )
    local sortedTypeArr = {}
    for k, v in ipairs(types) do
        for index, value in pairs(array) do
            if tonumber(v) == index then
                table.insert(sortedTypeArr, value)
                break
            end
        end
    end
    return sortedTypeArr
end

--[[********************************************************************************************
 * getResourceIconByType -- 根据物品类型，返回物品的数量                                            *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       type : 物品类型，共定义了4个，值为 1 - 4                                                  *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getResourceNumByType(type)
    if self.resources ~= nil then 
        for _, v in pairs(self.resources) do
            if v.resourceType == type then
                return tonumber(v.resourceValue)
            end
        end
    end
    return 0
end

--[[********************************************************************************************
 * getResourceIconByType -- 根据物品类型，返回物品的icon名称                                        *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       type : 物品类型，共定义了4个，值为 1 - 4                                                  *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getResourceIconByType(type)
    return CCCommonUtilsForLua:call("getParamByGroupAndKey", "arkham_res", "type", type, "icon")
end

--[[********************************************************************************************
 * getResourceByType -- 根据物品类型，返回物品详细数据                                              *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       type : 物品类型，共定义了4个，值为 1 - 4                                                  *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:getResourceByType(type)
    local resourceData = {}

    resourceData.icon = self:getResourceIconByType(type)

    resourceData.resourceType = type
    if self.resources ~= nil then 
        for _, v in pairs(self.resources) do
            if v.resourceType == type then
                resourceData.limit = v.resourceLimit
                resourceData.resourceValue = v.resourceValue
                resourceData.resourceCreateEffectId = v.resourceCreateEffectId
                resourceData.resourceCreateEffect = v.resourceCreateEffect
            end
        end
    end
        
    if resourceData.limit == nil then 
        resourceData.limit = 0
        resourceData.resourceValue = 0
    end

    return resourceData
end

--[[********************************************************************************************
 * openAreaListView -- 打开区域列表界面                                                           *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       data : 区域列表网络数据                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:openAreaListView(areaArr)
    local view = Drequire("game.ArkhamFactory.View.ArkhamFactoryAreaListView"):create(areaArr)
    PopupViewController:addPopupInView(view)
end

--[[********************************************************************************************
 * openRoomMapView -- 打开区域房间地图界面                                                        *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       areaId : 区域Id                                                                        *
 *       data   : 区域内的房间的网络数据                                                           *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:openRoomMapView(needClose, areaId, roomId, netData)
    if needClose then 
        gNotifierCenter:trigger(Events.OnClosePrevRoomMapView)
    end
    local view = Drequire("game.ArkhamFactory.MapView.ArkhamFactoryRoomMapView"):create(areaId, roomId, netData)
    PopupViewController:addPopupInView(view)
end

--[[********************************************************************************************
 * openRoomView -- 打开房间界面                                                                  *
 *                                                                                             *
 * PARMA:                                                                                      *
 *       roomId : 房间Id                                                                        *
 *       data   : 房间的网络数据                                                                  *
 *                                                                                             *
 *=============================================================================================]]
function ArkhamFactoryController:openRoomView(roomId, netData)
    ----dump(netData, "打开房间， 房间的网络数据")
    local config = self:findRoomConfigById(roomId)
    if config == nil then return end
    self.roomViewFactory:createView(config, netData)
end

-- 判断area是否播放光效
function ArkhamFactoryController:areaLightVisble(areaId)
    if self.areaData == nil or self.areaData[areaId] == nil then 
        return false
    end
    local isShow = false
    local areaConfig = self.areaData[areaId]
    if areaConfig[1] then
        for index, value in ipairs(areaConfig) do
            if value[2] == "0" then
                isShow = true
                break
            end
        end
    end
    return isShow
end

-- 判断room是否播放光效
function ArkhamFactoryController:roomLightVisble(areaId,roomId)
    local isShow = false
    local areaConfig = self:findAreaConfigById(areaId)
    if areaConfig ~= nil and areaConfig.guide then
        local guideArr = string.split(areaConfig.guide, "|")
        for index, value in ipairs(guideArr) do
            if value == roomId then
                isShow = true
                break
            end
        end
    end
    return isShow
end

-- 单个阿卡姆房间战力
function ArkhamFactoryController:getSingleArkhamPower(gp, areaLv)
	local summary = PowerCtrl:getInstance():getSummary("SingleArkham")
	local power = summary:summaryPower(gp, areaLv)
	return power
end

return ArkhamFactoryController
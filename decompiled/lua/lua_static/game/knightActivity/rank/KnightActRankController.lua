local KnightActRankController = class("KnightActRankController")
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
local __instance = nil

function KnightActRankController:getInstance(  )
    if not __instance then
        __instance = KnightActRankController.new()
    end
    return __instance
end

function KnightActRankController:ctor()
    self.localPlayerData = {} --本服玩家排行榜数据
    self.allPlayerData = {} --全服玩家排行
    self.serverData = {} --服务器排行
    self.myLocalPlayerRank = -1 --玩家本服排行
    self.myAllPlayerRank = -1 --玩家全服排行
    self.myServerRank = -1 --本服服务器排行
    self.calcEndTime = 0 --排行榜结算时间
    self.localPlayerTotalSize = 0
    self.allPlayerTotalSize = 0
    self.serverTotalSize = 0
end

--@desc: type:1-本服 2-全服 3-服务器全服
function KnightActRankController:reqRankData(type,page,pageSize)
    utils.requestServer(KnightActConstData.COMMAND.getRankData,{
        {"page",CCInteger:create(page)},
        {"pageSize",CCInteger:create(pageSize)},
        {"type",CCInteger:create(type)}},nil,function(tbl)
        self:parseRankData(type,tbl)            
    end)
end

function KnightActRankController:parseRankData(type,tbl)
    -- dump(tbl,"hxq parseRankData tbl is ")
    for k,v in ipairs(tbl.rankInfos or {}) do
        v.knight_type = type
        if type ~= 3 then
            local icon,title = self:getKnightIconAndTitle(atoi(v.level),atoi(v.subLevel))
            v.knightIcon = icon
            v.knightTitle = title
        end
    end
    if type == 1 then
        self.localPlayerData = tbl.rankInfos
        self.myLocalPlayerRank = tonumber(tbl.selfRank)
        self.localPlayerTotalSize = tonumber(tbl.totalSize)
    
    elseif type == 2 then
        self.allPlayerData = tbl.rankInfos
        self.myAllPlayerRank = tonumber(tbl.selfRank)
        self.allPlayerTotalSize = tonumber(tbl.totalSize)
    
    elseif type == 3 then
        self.serverData = tbl.rankInfos
        self.myServerRank = tonumber(tbl.selfRank)
        self.serverTotalSize = tonumber(tbl.totalSize)
    end
    self.calcEndTime = tonumber(tbl.calcEndTime)/1000
    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.getRankData)
end

function KnightActRankController:getRankDataByGroup(type)
    if type == 1 then
        return self.localPlayerData, self.myLocalPlayerRank, self.localPlayerTotalSize
    elseif type == 2 then
        return self.allPlayerData, self.myAllPlayerRank, self.allPlayerTotalSize
    elseif type == 3 then
        return self.serverData, self.myServerRank, self.serverTotalSize
    end
end

function KnightActRankController:openRankViewByIndex(viewSize,index)
    if not CCCommonUtilsForLua:isFunOpenByKey(KnightActConstData.rankViewFunKey) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
        return
    end
    if nil == index then 
        index = 1
    end
    local view = Drequire("game.knightActivity.rank.KnightActRankView").new(viewSize,index)
    return view
end

function KnightActRankController:getKnightIconAndTitle(level,subLevel)
    local icon,name = "knight_lit_0.png",getLang("682130")
    local index = level*100 + subLevel
    if self.levelXml == nil then
        self.levelXml = {}
        local xml = CCCommonUtilsForLua:getGroupByKey(KnightActConstData.XMLConfig.level)
        for _,v in pairs(xml) do
            local _sName = getLang(v.name).."+"..v.knight_sub_level
            local t = {icon = v.pic_small .. ".png",name = _sName}
            local _index = atoi(v.knight_level) * 100 + atoi(v.knight_sub_level)
            self.levelXml[_index] = t
        end
    end
    if self.levelXml[index] then
        icon = self.levelXml[index].icon
        name = self.levelXml[index].name
    end
    return icon,name
end

return KnightActRankController
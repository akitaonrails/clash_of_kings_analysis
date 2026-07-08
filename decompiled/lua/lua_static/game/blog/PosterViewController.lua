--@Description: 
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-07 10:27:13

local PosterViewController = class("PosterViewController")
local _instance = nil

local POSTER_COMMAND = {
    STATE = "poster.info",  --分享状态
    SHARE = "poster.share", --分享奖励
    VOTE  = "poster.vote"   --海报投票 
}

function PosterViewController:getInstance( )
    if _instance == nil then
        _instance = PosterViewController.new()
    end
    return _instance
end

function PosterViewController:ctor( )   
    self.posterRewardInfo = {} --需求变更：每个海报第一次分享可以领奖 key:id value:{rewardId,state}
    self.xmlData = {}
    self:initData()
end

function PosterViewController:purge( )
    _instance = nil
end

--检查下载动态资源
function PosterViewController:initData( )
    self.xmlData = CCCommonUtilsForLua:getGroupByKey("function_newsletter")
    for k,v in pairs(self.xmlData) do
        local startTime = CCCommonUtilsForLua:call("UTCDataToTimeStamp", v.start_time)
        local endTime =  CCCommonUtilsForLua:call("UTCDataToTimeStamp", v.end_time)
        v.startTime = startTime
        v.endTime = endTime
    end
    self:reqShareState()
end

--检查资源
function PosterViewController:checkAndLoadRes(id,load)
    if id == nil then
        return false
    end
    local res = false
    --取出正确的文件名
    local fileName = self.xmlData[id].fileName
    local dypath = cc.FileUtils:getInstance():getWritablePath()
    local path = table.concat( {dypath,"lua/",fileName,"/resources/activity_",fileName,"_new.plist"})
    if cc.FileUtils:getInstance():isFileExist(path) then
        res = true
        if load then
            cc.SpriteFrameCache:getInstance():addSpriteFrames(path)
        end
    else
        dump(path,"PosterViewController:checkAndLoadRes failed path is:")
    end
    return res
end

--获取合法的海报数据
function PosterViewController:checkAndGetData( )
    local res = {}
    local now = getTimeStamp()
    local language = LocalController:call("getLanguageFileName")
    
    --检查数据
    local function checkLegal(skinId)	        
        --屏蔽语言
        local disable_language = self.xmlData[skinId].disable_language         
        if string.find(disable_language,language) then
            return false
        end
        --时间判断
        if now < self.xmlData[skinId].startTime or now > self.xmlData[skinId].endTime then   
            if atoi(self.xmlData[skinId].is_default) == 0 then
                return false
            end
        end	        		
        --资源,没有默认用英文
        local md5Str = isAndroid() and self.xmlData[skinId].androidmd5 or self.xmlData[skinId].iosmd5
        local t = string.splitNSep(md5Str,"|;")
        local md5
        local md5_en --en是默认
        for k,v in pairs(t) do
            if v[1] == language then
                md5 = v[2]
            end
            if v[1] == "en" then
                md5_en = v[2]
            end
        end
        local fileName = table.concat({skinId,"_",language})
        if md5 == nil then
            md5 = md5_en
            fileName = skinId.."_en"
        end
        --保存下正确的文件名称
        self.xmlData[skinId].fileName = fileName

        if LuaController:call("checkLib", fileName, md5) == false then
            LuaController:call("luaUpdateNewResource", fileName, md5, 7)
            return false
        end
        --检查通过
        return true
    end
    
    local temp = {}
    --筛选合法项
    for k,v in pairs(self.xmlData) do
        if checkLegal(v.id) then
            --配置了default的并且过期了，则只在没有任何一个合法项的时候显示
            if now < v.startTime or now > v.endTime then
                table.insert(temp, clone(v))
            else
                table.insert(res, clone(v))
            end
        end
    end
    local function sortFun(a,b)
        return atoi(a.show_priority) < atoi(b.show_priority)
    end
    table.sort(temp,sortFun)
    table.sort(res, sortFun)
    return #res == 0 and temp or res
end

--根据配置id获取rewardId
function PosterViewController:getRewardIdById(id)
    if self.posterRewardInfo[id] then
        return self.posterRewardInfo[id].rewardId
    end
end

--根据配置id获取海报是否已领奖过
function PosterViewController:getPosterStateById(id)
    if self.posterRewardInfo[id] then
        return self.posterRewardInfo[id].state
    end
end

--根据配置id获取海报是否已领奖过
function PosterViewController:getVoteStateById(id)
    if self.posterRewardInfo[id] then
        return self.posterRewardInfo[id].voteState
    end
end

--今日是否已分享过
function PosterViewController:reqShareState( )
    utils.requestServer(POSTER_COMMAND.STATE, {}, nil, function(data)
        -- dump(data,"hxq PosterViewController:reqShareState data is ")
        if data.configs then
            self.posterRewardInfo = {}
            for k,v in pairs(data.configs) do
                self.posterRewardInfo[v.id] = {rewardId = v.rewardId, 
                    state = atoi(v.is_shared) == 1,
                    voteState = atoi(v.like) ~= -1 -- -1未表态， 0反感 1喜欢
                } 
            end
        end
        CCSafeNotificationCenter:postNotification("msg.posterView.update")       
    end)  
end

--分享成功，请求分享奖励
function PosterViewController:reqShareReward(id)
    if self:getPosterStateById(id) then
        return
    end
    utils.requestServer(POSTER_COMMAND.SHARE, {{"id",CCString:create(id)}}, nil, function(data)
        -- dump(data,"hxq PosterViewController:reqShareReward data is ")
        CCCommonUtilsForLua:call("flyHint", "", "", _lang("140207"))
        if data.success then
            local id = data.infoDic.id
            self.posterRewardInfo[id].state = true
        end
        CCSafeNotificationCenter:postNotification("msg.posterView.update")      
    end)
end

function PosterViewController:votePosterById(id,like)
    utils.requestServer(POSTER_COMMAND.VOTE, {{"id",CCString:create(id)},{"like",CCInteger:create(like)}}, nil, function(data)
        if data.success then
            local id = data.infoDic.id
            self.posterRewardInfo[id].voteState = true
        end
        CCSafeNotificationCenter:postNotification("msg.posterView.update")      
    end)
end

return PosterViewController
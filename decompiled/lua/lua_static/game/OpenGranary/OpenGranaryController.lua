--[[
    OpenGranaryController
    开仓放粮-Controller
]]

local _instance = nil
local OpenGranaryController = class("OpenGranaryController")

function OpenGranaryController.getInstance()
    if not _instance then
        _instance = OpenGranaryController.new()
    end

    return _instance
end

function OpenGranaryController:ctor()
    self.m_granary_info = {}
    return self
end

function OpenGranaryController:purge()
	if _instance then
		_instance = nil
	end
end

-- 放置粮仓
function OpenGranaryController:placeGranary(itemId)
    if not CCCommonUtilsForLua:isFunOpenByKey("granary_open") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313")) --146313=功能暂未开放，敬请期待！
        return
    end

    self.m_itemId = itemId -- 使用的道具
    -- 判断跨服
    local cross = PlayerInfoController:getCrossFightSrcServerId()
    if cross and cross == - 1 then
        LuaWorldController:setPlaceData({
            type = 7,
        })
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
end

function OpenGranaryController:getGranaryFigure()
    local sprNode = cc.Node:create()
    local pic = "icon_granary.png"
    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setAnchorPoint(cc.p(0.5, 0))
    sprNode:addChild(spr)

    return sprNode
end

function OpenGranaryController:startPlaceCmd(index)
    local cmd = Drequire("game.OpenGranary.OpenGranaryPutCommand").create(index, self.m_itemId)
    cmd:send()
end

function OpenGranaryController:sendChatMessage(index)
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") then
        local point = WorldController:call('getPointByIndex', index)
        local dialog = "571510"

        local mineUid = playerInfo:getProperty("uid")
        local myAllianceId = playerInfo:call("getAllianceId")
        
        local param = 
        {
            key = "OpenGranary",
            uid = mineUid,
            index = index
        }
        --回调参数
        local json = require("CommonLib.dkjson")
        local paramStr = json.encode(param)
    
        local tData = {
            channelType = 1,
            channelId = myAllianceId,
            content = dialog,
            post = 39,
            extra = 
            {
                sourceType = 1,
                isShowHorn = 0,
                isSelfCanClick = 1,
                recordClickStatu = 0,
                bubbleImageName = "https://asset.cok.chat/100001/image/bubble/godgift/chat_bubble_god_gift_{isSelfMessage}_normal_v1.9.png",
                
                contentInfo = 
                {
                    contentType = 2,
                    textColor = "#b5602d",
                    clickInfo =
                    {
                        jumpType = 1,
                        param = paramStr,
                    },
                    replaceWords = 
                    {
                        {
                            content =  CC_ITOA(point.x)..":"..CC_ITOA(point.y),
                            contentType = 1,
                            color = "#0000ff",
                            underlineColor = "#0000ff",
                            clickInfo =
                            {
                                jumpType = 1,
                                param = paramStr,
                            },
                        },
                    }
                }
            }
        }
    
        require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("681118"))
    else
        -- CCCommonUtilsForLua:call("flyText", getLang("111138"));
    end
end

--2019新版聊天消息回调
function OpenGranaryController:handleClickMessage(pData)
    local shareKey = pData.key
    local index = pData.index
    if shareKey and index then
        if isCrossServerNow() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
        else
            PopupViewController:call("forceClearAll", true)
            if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
                local point = WorldController:call("getPointByIndex", index)
                WorldMapView:call("gotoTilePoint", point)
                WorldMapView:call("openTilePanel", index)
            else
                SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
            end
        end
    end
end

function OpenGranaryController:sendGetInfoCmd(cityIndex)
    local cmd = Drequire("game.OpenGranary.OpenGranaryInfoCommand").create(cityIndex)
    cmd:send()
end

function OpenGranaryController:sendGetHistoryCmd(cityIndex)
    local cmd = Drequire("game.OpenGranary.OpenGranaryHistoryCommand").create(cityIndex)
    cmd:send()
end

function OpenGranaryController:updateGranaryInfo(index, params)
    local startTime = atoi(params["startTime"])
    local endTime = atoi(params["endTime"])

    if self.m_granary_info[index] == nil then
        self.m_granary_info[index] = {}
    end

    local granary_info = {}
    granary_info.startTime               = math.ceil(startTime/1000)
    granary_info.endTime                 = math.ceil(endTime/1000)
    granary_info.duringTime              = math.ceil((endTime - startTime)/1000)
    granary_info.all_collect             = atoi(params.all_collect)/10000            -- 全部被收集的百分比   万分之几
    granary_info.self_collect            = atoi(params.self_collect)/10000           -- 自己收集的百分比     万分之几
    granary_info.self_collect_limit      = atoi(params.self_collect_limit)/10000     -- 最高自己可以收集多少  万分之几
    granary_info.self_collect_time       = atoi(params.self_collect_time)            -- 自己今天已经收集了多少个粮仓
    granary_info.self_collect_time_limit = atoi(params.self_collect_time_limit)      -- 最多可以收集多少个粮仓
    granary_info.myLord                  = tonumber(params.myLord)                       -- 玩家今日已经搬运的负重
    granary_info.myLordLimit             = tonumber(params.myLordLimit)                  -- 玩家每天搬运的负重上限

    granary_info.resInfo = {}
    for _, value in ipairs(params["resInfo"]) do
        if value then
            local temp = {}
            temp.maxCount = atoi(value["maxCount"])
            temp.curCount = math.round(temp.maxCount * (1 - granary_info.all_collect))
            temp.resType  = tonumber(value["resType"])
            granary_info.resInfo[temp.resType] = temp
        end
    end

    self.m_granary_info[index] = granary_info
end

function OpenGranaryController:getGranaryInfo(index)
    if self.m_granary_info then
        local granary_info =  self.m_granary_info[index]
        if granary_info == nil or granary_info.endTime < getTimeStamp() then
            self.m_granary_info[index] = nil
            return nil
        else
            return granary_info
        end
    end

    return nil
end

return OpenGranaryController

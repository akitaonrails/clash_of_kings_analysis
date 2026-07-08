

local chatPusher = class("chatPusher")
utils.chatPusher = chatPusher

local ChannelTypeMap = {
    world = 0,
    alliance = 1,
    private = 2,
    group = 3,
    world_and_alliance = 100
}

function chatPusher:ctor(  shareKey, dialogId, data, params, paramStr_data, need_save )
    self.m_all_params = { shareKey, dialogId, data, params, paramStr_data, need_save }
end

function chatPusher:send( paramStr_data, channelType, succees_notice )
    local playerInfo = GlobalData:call("getPlayerInfo")
    if (channelType == 'alliance' or channelType == 'world_and_alliance') and not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("106204"))
        return
    end

    local shareKey, dialogId, data, params, paramStr_data_init, need_save = unpack(self.m_all_params)

    local uid = playerInfo:getProperty("uid")
    local lastShareKey = string.join('',shareKey,channelType)
    local lastShareTime = nil
    if need_save then
        lastShareTime = cc.UserDefault:getInstance():getIntegerForKey(lastShareKey, 0)
    else
        lastShareTime = self.m_lastShareTime or 0
    end

    local cdTime,overTimeTip,bubbleImageName,title = unpack(params or {})
    cdTime = cdTime or 0
    
    overTimeTip = overTimeTip or "41576176"
    bubbleImageName = bubbleImageName or ""
    title = title or ""
    local param_data = {
        key = shareKey,
    }
    
    local now = getTimeStamp()
    if lastShareTime > 0 and now - lastShareTime < cdTime then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(overTimeTip))
        return
    end

    paramStr_data = paramStr_data or paramStr_data_init
    if not table.isNilOrEmpty(paramStr_data) then
        table.merge(param_data,paramStr_data)
    end
    
    local myAllianceId = playerInfo:call("getAllianceId")
    
    local tData = self.m_tData
    if not tData then
        local json = require("CommonLib.dkjson")
        local paramStr = json.encode(param_data)

        tData = {
            channelType = ChannelTypeMap[channelType],
            channelId = myAllianceId,
            content = dialogId,
            post = 41,
            extra = 
            {
                sourceType = 1,
                isShowHorn = 0,
                isSelfCanClick = 1,
                recordClickStatu = 0,
                bubbleImageName = bubbleImageName,
                -- clickedBubbleImageName = clickedBubbleImageName,
                titleInfo = 
                {
                    content = title,
                    contentType = "2",
                },
                contentInfo = 
                {
                    contentType = 2,
                    textColor = "#b5602d",
                    -- clickedTextColor = "#949494",
                    clickInfo =
                    {
                        jumpType = 1,
                        param = paramStr,
                    },
                    replaceWords = type(data) == "table" and data or 
                    {
                        {
                            content = data,
                            contentType = 1,
                        }
                    }
                }
            }
        }
    end
    require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
    CCCommonUtilsForLua:call("flyHint", "", "", succees_notice or getLang("105552"))
    if need_save then
        cc.UserDefault:getInstance():setIntegerForKey(lastShareKey, now)
        CCUserDefault:sharedUserDefault():flush()
    else
        self.m_lastShareTime = now
    end
end

return chatPusher
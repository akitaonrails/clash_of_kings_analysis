--[[
    BargainKingController
    砍价王-Controller
]]

local _instance = nil
local BargainKingController = class("BargainKingController")
local nMaxBoxNum = 5
local _get_default_temp_list = function()
    return {"","","","",""}
end
function BargainKingController.getInstance()
    if not _instance then
        _instance = BargainKingController.new()
    end

    return _instance
end

function BargainKingController:ctor()

end

function BargainKingController:purge()
    if _instance then
        _instance = nil
    end
end

-- 砍价王放置
function BargainKingController:placeBargainKing()
    -- if not CCCommonUtilsForLua:isFunOpenByKey("granary_open") then
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313")) --146313=功能暂未开放，敬请期待！
    --     return
    -- end

    -- 判断跨服
    local cross = PlayerInfoController:getCrossFightSrcServerId()
    if cross and cross == - 1 then
        LuaWorldController:setPlaceData({
            type = 8,  -- 砍价王放置
        })
    else
        -- 跨服状态，无法查看或放置
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
    end
end

function BargainKingController:getBargainKingFigure()
    CCLoadSprite:call("loadDynamicResourceByName", "BargainKing_face")
    local sprNode = cc.Node:create()
    local pic = "bargainking_stall.png"
    local spr = CCLoadSprite:call("createSprite", pic)
    spr:setAnchorPoint(cc.p(0.5, 0))
    sprNode:addChild(spr)

    return sprNode
end

function BargainKingController:startPlaceCmd(index)
    local function _callback_share(pointId)
        self:sendShareCmd(ChatChannelType.COUNTRY, pointId)
        self:sendShareCmd(ChatChannelType.ALLIANCE, pointId)
    end 
    local cmd = Drequire("game.FestivalActivities.BargainKing.BargainKingPutCommand").create(index, _callback_share)
    cmd:send()
end

-- function BargainKingController:startMoveCmd(index)
--     local function callBack(data)
--         -- 更新资源
--         CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
--     end
--     self.m_placeIndex = index
--     local cmd = Drequire("game.FestivalActivities.BargainKing.BargainKingMoveCommand").create(callBack, index)
--     cmd:send()
-- end

function BargainKingController:sendChatMessage(index, channelType)
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") then
        local point = WorldController:call('getPointByIndex', index)
        local dialog = "52045245"

        local mineUid = playerInfo:getProperty("uid")
        local myAllianceId = playerInfo:call("getAllianceId")
        
        local param = 
        {
            key = "BargainKing",
            uid = mineUid,
            index = index
        }
        --回调参数
        local json = require("CommonLib.dkjson")
        local paramStr = json.encode(param)
    
        local channelId = nil
        if channelType == ChatChannelType.COUNTRY then
            channelId = PlayerInfoController:getCurrentServerId()
        elseif channelType == ChatChannelType.ALLIANCE then
            channelId = myAllianceId
        end
        
        local tData = {
            channelType = channelType,
            channelId = tostring(channelId),
            content = dialog,
            post = 39,
            extra = 
            {
                sourceType = 1,
                isShowHorn = 0,
                isSelfCanClick = 1,
                recordClickStatu = 1,
                bubbleImageName = "https://asset.cok.chat/100001/image/bubble/gameshare/chat_bubble_game_share_{isSelfMessage}_clicked_v1.9.png",
                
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
function BargainKingController:handleClickMessage(pData)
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

-- 获取自己摊位信息
function BargainKingController:sendGetInfoCmd()
    local cmd = Drequire("game.FestivalActivities.BargainKing.BargainKingInfoCommand").create()
    cmd:send()
end

-- 获取其他人摊位信息
function BargainKingController:sendGetOtherInfoCmd(stallUid)
    local cmd = Drequire("game.FestivalActivities.BargainKing.OtherBargainKingInfoCommand").create(stallUid)
    cmd:send()
end

-- 选择摊位道具
function BargainKingController:sendSelectGoodsCmd(stallGoodsId)
    local cmd = Drequire("game.FestivalActivities.BargainKing.BargainKingSelectGoodsCommand").create(stallGoodsId)
    cmd:send()
end

-- 购买摊位道具
function BargainKingController:sendBuyGoodsCmd()
    local cmd = Drequire("game.FestivalActivities.BargainKing.BargainKingBuyCommand").create()
    cmd:send()
end

-- 帮别人砍价
function BargainKingController:sendBargainCmd(stallUid)
    local cmd = Drequire("game.FestivalActivities.BargainKing.BargainKingBargainCommand").create(stallUid)
    cmd:send()
end

-- 分享
function BargainKingController:sendShareCmd(type, pointId)
    -- type int 0=王国 1=联盟
    local cmd = Drequire("game.FestivalActivities.BargainKing.BargainKingShareCommand").create(type, pointId)
    cmd:send()
end

function BargainKingController:startShareCmdOnChangeWorldMap()
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross == -1 then
        if self:getBargainKingInfo() == nil then
            self:sendGetInfoCmd()
            self.m_isGetInfoCmdCallBackShare = true
        else
            self:sendShareCmdOnChangeWorldMap()
        end
    end
end

function BargainKingController:sendShareCmdOnChangeWorldMap()
    -- 到最低价 或 无砍价次数
    if self.m_bargainKingInfo.nowPrice <= self.m_bargainKingInfo.minPrice or self.m_bargainKingInfo.remainBargainNum <= 0 then
        return 
    end
    
    local now = getTimeStamp()

    --- 王国
    while true do
        local _nextPushKingdomTime = atoi(self.m_bargainKingInfo.nextPushKingdomTime)/1000
        if _nextPushKingdomTime - now > 0 then
            break
        end

        local _share_king = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", "57619", "share_king")
        if _share_king == "" or atoi(_share_king) == nil or atoi(_share_king) < 0 then
            break
        end

        _share_king = atoi(_share_king) * 60
        if self.m_lastShareKingTime == nil then
            self.m_lastShareKingTime = CCUserDefault:sharedUserDefault():getStringForKey("bargain_king_savekey_", 0)    
        end

        if (now - self.m_lastShareKingTime) > atoi(_share_king) then -- 可以自动分享
            self.m_lastShareKingTime = now
            CCUserDefault:sharedUserDefault():setStringForKey("bargain_king_savekey_", self.m_lastShareKingTime)  
            self:sendShareCmd(ChatChannelType.COUNTRY, self.m_bargainKingInfo.pointId )
        end

    -----------end    
        break;
    end

    --- 联盟
    while true do    
        local m_nextPushAllianceTime = atoi(self.m_bargainKingInfo.nextPushAllianceTime)/1000
        if m_nextPushAllianceTime - now > 0 then
            break
        end

        local _share_alliance = CCCommonUtilsForLua:getPropByIdGroup("activity_panel", "57619", "share_alliance")
        if _share_alliance == "" or atoi(_share_alliance) == nil or atoi(_share_alliance) < 0 then
            break
        end

        _share_alliance = atoi(_share_alliance) * 60
        if self.m_lastShareAllianceTime == nil then
            self.m_lastShareAllianceTime = CCUserDefault:sharedUserDefault():getStringForKey("bargain_alliance_savekey_", 0)    
        end

        if (now - self.m_lastShareAllianceTime) > atoi(_share_alliance) then -- 可以自动分享
            self.m_lastShareAllianceTime = now
            CCUserDefault:sharedUserDefault():setStringForKey("bargain_alliance_savekey_", self.m_lastShareAllianceTime)  
            self:sendShareCmd(ChatChannelType.ALLIANCE, self.m_bargainKingInfo.pointId )
        end

    -----------end
        break;
    end
end

-- 砍价记录
function BargainKingController:sendGetLogCmd(stallUid)
    local cmd = Drequire("game.FestivalActivities.BargainKing.BargainKingLogCommand").create(stallUid)
    cmd:send()
end

function BargainKingController:updateBargainKingInfo(params)
    --[[
        rewardId    String 道具奖励id   1234;1234;1234;1234
        goodsId     String 商品id   1234;1234;1234;1234
        costPrice   int    原价(存在商品才返回)
        minPrice    int    最低价(存在商品才返回)
        nowPrice    int    现价(存在商品才返回)
        pointId     int    摊位点id(存在商品才返回) 0 代表没有放
        showBarginInfoNum   int     展示的砍价记录条数
        bargainInfo Array  我的摊位的砍价记录
            name            String  砍价人姓名
            bargain         int     砍价
            bargainTime     long    砍价时间
            isBargainKing   boolean 是否是砍价王 true false
        allGoods    Array    全部商品信息
            id              String  id
            costPrice       int     原价
            minPrice        int     最低价
            rewardId        String  道具奖励id
        nextReplaceGoodsTime    long    下次换商品时间
        nextPushKingdomTime     long    下次王国求助时间
        remainPushKingdomNum    int     剩余王国求助次数
        nextPushAllianceTime    long    下次联盟求助时间
        remainPushAllianceNum   int     剩余联盟求助次数
        remainBargainNum        Int     当前摊位剩余砍价次数
    ]]
    self.m_bargainKingInfo = params
    if self.m_bargainKingInfo then
        self.m_bargainKingInfo.pointId = tonumber(self.m_bargainKingInfo.pointId)
        self.m_bargainKingInfo.costPrice = atoi(self.m_bargainKingInfo.costPrice)
        self.m_bargainKingInfo.minPrice = atoi(self.m_bargainKingInfo.minPrice)
        self.m_bargainKingInfo.nowPrice = atoi(self.m_bargainKingInfo.nowPrice)
        self.m_bargainKingInfo.remainBargainNum = atoi(self.m_bargainKingInfo.remainBargainNum)
        self:resetTempGoodList();

        -- 切换场景是 发送 分享消息是 请求的数据  后 继续处理分享
        if self.m_isGetInfoCmdCallBackShare then
            self.m_isGetInfoCmdCallBackShare = false
            self:sendShareCmdOnChangeWorldMap()
        end
    end
end

function BargainKingController:updateBargainKingTime(params)
    --[[
        nextPushKingdomTime     long    下次王国求助时间
        remainPushKingdomNum    int     剩余王国求助次数
        nextPushAllianceTime    long    下次联盟求助时间
        remainPushAllianceNum   int     剩余联盟求助次数
    ]]
    if self.m_bargainKingInfo then 
        self.m_bargainKingInfo.nextPushKingdomTime   = params.nextPushKingdomTime
        self.m_bargainKingInfo.remainPushKingdomNum  = params.remainPushKingdomNum
        self.m_bargainKingInfo.nextPushAllianceTime  = params.nextPushAllianceTime
        self.m_bargainKingInfo.remainPushAllianceNum = params.remainPushAllianceNum
    end
end


function BargainKingController:getBargainKingInfo()
    return self.m_bargainKingInfo
end

function BargainKingController:getRewardIds()
    if self.m_bargainKingInfo and self.m_bargainKingInfo.rewardId then        
        local _rewardIds = string.split(self.m_bargainKingInfo.rewardId,";")    
        local _index = 1
        local _tempArray = {}
        for k, var in pairs(_rewardIds) do
            if var ~= "" then
                _tempArray[_index] = var
                _index = _index + 1
            end
        end
        return _tempArray
    end
    return {}
end

function BargainKingController:getGoodIds()
    local _rewardIds = self:getRewardIds()
    if not self.m_bargainKingInfo then
        return {}
    end

    local _allGoods = self.m_bargainKingInfo.allGoods or {}
    local _goodIds = {}
    for k = 1, #_rewardIds do
        for i, var in pairs(_allGoods) do
            if var.rewardId == _rewardIds[k] then
                table.insert(_goodIds, var.id)
            end
        end
    end
    return _goodIds
end

function BargainKingController:resetTempGoodList()
    self.m_tempGoods = _get_default_temp_list()
    local _goodList =  self:getGoodIds()
    local _index = 1
    for k, var in pairs(_goodList) do
        if var ~= "" then
            self.m_tempGoods[_index] = var
            _index = _index + 1
        end
    end
end

function BargainKingController:getTempGoodList()
    self.m_tempGoods = self.m_tempGoods or _get_default_temp_list()
    return self.m_tempGoods
end

function BargainKingController:addGood2TempList(nIdx, goodId)
    self.m_tempGoods = self.m_tempGoods or _get_default_temp_list()
    self.m_tempGoods[nIdx] = goodId
    CCSafeNotificationCenter:call("postNotification", "BargainKingGoodsRootView:updateView")
end

function BargainKingController:deleteTempGoodByIndex(nIdx)
    self.m_tempGoods = self.m_tempGoods or _get_default_temp_list()
    self.m_tempGoods[nIdx] = ""
    CCSafeNotificationCenter:call("postNotification", "BargainKingGoodsRootView:updateView")
end


return BargainKingController

-- 联盟锦标赛控制类 ConferenceTournamentController

local ConferenceTournamentController = class("ConferenceTournamentController")
local _ConferenceTournamentController_ = _ConferenceTournamentController_ or nil

function ConferenceTournamentController.getInstance()
    if not _ConferenceTournamentController_ then
        _ConferenceTournamentController_ = ConferenceTournamentController.new()
    end
    return _ConferenceTournamentController_
end

function ConferenceTournamentController:ctor()
    self:getDataConfig()
end

function ConferenceTournamentController:purge()
    self.rewardRatio = nil
    self.battleAniTime = nil
    self.maxAllianceLevel = nil
    self.rewardData = nil
    self.casleLevelLimit = nil
    self.petId = nil
    self.seasonParams = nil
end

function ConferenceTournamentController:createUIIcon() 
    local normalServer = not isCrossServerNow()
    local funOpen = CCCommonUtilsForLua:isFunOpenByKey("alliance_tournament")
    local resOk = DynamicResourceController2:call("checkDynamicResource", "ConferenceTournament_face")
    if normalServer and funOpen and resOk then
        self:tryCreateIcon()
    end
end

function ConferenceTournamentController:getIconConfig()
	return { iconName = "game.ConferenceTournament.ConferenceTournamentUIEnterIcon", iconType = 6, order = 2 }
end

function ConferenceTournamentController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function ConferenceTournamentController:getDataConfig()
    self.rewardRatio = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_tournament", "k1"))
    self.battleAniTime = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_tournament", "k2"))
    self.maxAllianceLevel = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_tournament", "k3")) or 26
    self.casleLevelLimit = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_tournament", "k4")) or 26
    self.petId = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_tournament", "k5") or "52260962"
    local k6 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "alliance_tournament", "k6")
    self.seasonParams = k6 == "" and "teamLevel,teamTurn" or k6

    self.rewardData = {}
    local tempData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_tournament_rank_reward")
    if xmlData then
        for k,v in pairs(xmlData) do
            if tempData[v.level] then
                table.insert(tempData[v.level], v)
            else
                tempData[v.level] = {v}
            end
        end

        for k, v in pairs (tempData) do
            table.sort(v, function (a, b)
                return atoi(a.start_rank) < atoi(b.start_rank)
            end)
            local tmp = {
                level = k,
                data = v
            }
            table.insert(self.rewardData, tmp)
        end
        table.sort( self.rewardData, function ( a, b )
            return atoi(a.level) > atoi(b.level)
        end )
    end
end

function ConferenceTournamentController:getSelfAllianceId()
    local selfAllianceId = ""
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
    if allianceInfo then
        selfAllianceId = allianceInfo:getProperty('uid')
    end
    return selfAllianceId
end

function ConferenceTournamentController:getBattleRoundDes(teamNum)
    local des = ""
    teamNum = atoi(teamNum)
    if teamNum == 2 then
        des = getLang("10200436")
    elseif teamNum == 4 then
        des = getLang("45000733")
    else
        des = getLang("52248383", teamNum)
    end
    return des
end

function ConferenceTournamentController:setRedPot2ClickTime()
    local nowTime = getWorldTime()
    cc.UserDefault:getInstance():setIntegerForKey("ConferenceTournamentRedPot" .. utils.getSelfUid(), nowTime)
    cc.UserDefault:getInstance():flush()
end

function ConferenceTournamentController:canRedPot2Show()
    local lastShowTime = cc.UserDefault:getInstance():getIntegerForKey("ConferenceTournamentRedPot" .. utils.getSelfUid(), 0)
    local nowTime = getWorldTime()
    local showRedPot2 = nowTime - lastShowTime > 24*60*60*5
    return showRedPot2
end

function ConferenceTournamentController:addCTRedPot(parent, pos)
    if self.ctRedPot == nil then
        local pot = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
        pot:setScale(0.8)
        parent:addChild(pot)
        pot:setPosition(pos)
        pot:setVisible(false)
        self.ctRedPot = pot
    end
end

function ConferenceTournamentController:updateCTRedPotData(tbl, status1, status2)
    if tbl then
        self.redPotData = {false, false}
        local MAINSTATE = {
            NONE = -1,
            SIGN = 0,
            MATCH = 2,
            MATCHEND = 4,
            BATTLE = 5,
            LIVE = 6,
            PLAY = 7,
            REST = 8,
        }
        local canApplyTeam = atoi(tbl.canApplyTeam)
        local state = atoi(tbl.state)
        local mineState = atoi(tbl.mineState)
        if canApplyTeam == 1 
        and (state == MAINSTATE.MATCHEND 
            or state == MAINSTATE.BATTLE 
            or state == MAINSTATE.LIVE 
            or state == MAINSTATE.PLAY)
        and self:canRedPot2Show() then
            self.redPotData[2] = true
        end
        if mineState ~= 1 and state == MAINSTATE.SIGN then
            self.redPotData[1] = true
        end
    elseif status1 ~= nil and self.redPotData then
        self.redPotData[1] = status1
    elseif status2 ~= nil and self.redPotData then
        self.redPotData[2] = status2
    end
end

function ConferenceTournamentController:updateCTRedPotStatus()
    if self.ctRedPot and self.redPotData then
        self.ctRedPot:setVisible(self.redPotData[1] or self.redPotData[2])
    end
end

function ConferenceTournamentController:createColorText(parent, size, str)
    parent:removeAllChildren()
    if not string.isNilOrEmpty(str) then
        local text = IFHyperlinkText:call("create", str, size, true, false)
        text:setAnchorPoint(cc.p(0.5, 0.5))
        parent:addChild(text)
    end
end

function ConferenceTournamentController:updateRedPot(parent, type, isHide)
    local keyStr = string.format("ConferenceTournament_redPot_%s_%s", tostring(type), utils.getSelfUid())
    local isOpen = cc.UserDefault:getInstance():getIntegerForKey(keyStr, 0)
    if isOpen == 0 and not isHide then
        local posArr = {cc.p(55,55), cc.p(75,75)}
        local pot = CCLoadSprite:call("createSprite", "unlock_tipPt.png")
        pot:setScale(0.8)
        parent:addChild(pot)
        pot:setPosition(posArr[type])
        pot:setTag(20220325)
    else
        parent:removeChildByTag(20220325)
        cc.UserDefault:getInstance():setIntegerForKey(keyStr, 1)
        cc.UserDefault:getInstance():flush()
    end
end
function ConferenceTournamentController:shareToChat(applyNum,canApplyCount)
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("108105"))
        return
    end
    local mineUid = playerInfo:getProperty("uid")
    local myAllianceId = playerInfo:call("getAllianceId")
    local param = 
    {
        key = "ConferenceTournament_share",
        uid = mineUid,
      
    }
    --回调参数
    local json = require("CommonLib.dkjson")
    local paramStr = json.encode(param)
    local tData = {
        channelType = 1,
        channelId = myAllianceId,
        content = "52525425",--联盟锦标赛(CAT)我们联盟已报名{0}/{1},快来报名吧！
        post = 41,
        extra = 
        {     
            sourceType = 1,
            isShowHorn = 0,
            isSelfCanClick = 1,
            recordClickStatu = 0,
            bubbleImageName = "ecgnc_background_chat_bubble_business_travel_blessing",
            titleInfo = 
            {
                content = "52525424",--CAT报名邀请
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
                replaceWords = 
                {
                    {
                        content = applyNum,
                        contentType = 1,
                    },
                    {
                        content = canApplyCount,
                        contentType = 1,
                    }
                }
            }
            
        }
    }
   require("game.controller.ChatSharedController").onSharedChatDialogV2019(tData)
   CCCommonUtilsForLua:call("flyHint", "", "", getLang("111137"))
end
function ConferenceTournamentController:handlerMessageClick(shareKey, param)
   --跳转联盟锦标赛主界面
   ActivityController.getInstance():openActUI("57632")
   LogController:postEventLog("ConferenceTournamentEntrance_chat")
end
function ConferenceTournamentController:conferenceTournamentAction(dict)
    local action = dict:objectForKey("action"):getCString()
    if action == "open_conferenceTournamentView" then
        --跳转联盟锦标赛主界面
        ActivityController.getInstance():openActUI("57632")
        LogController:postEventLog("ConferenceTournamentEntrance_alliance")
    elseif action == "getIsOpen" then
    
        
        local mainCityLv = tonumber(FunBuildController:call("getMainCityLv"))
         mainCityLv = mainCityLv + FunBuildController:call("getMainCityHonorLv")
         local cityLimit = self.casleLevelLimit
         local isOpen = "0"
         if cityLimit 
            and mainCityLv >= cityLimit  
            and (not isCrossServerNow())
            and  CCCommonUtilsForLua:isFunOpenByKey("alliance_tournament") then
                isOpen = "1"
         end  
  

        if isOpen == "1" then
            DynamicResourceController2:call("checkDynamicResource", "ConferenceTournament_face")
            utils.requestServer('allianceTournament.getMainView', nil, nil, function ( tbl )
                 self.state = tonumber(tbl.state or -1)
                 CCSafeNotificationCenter:postNotification("msg_ConferenceTournament")
            end )
        end
        dict:setObject(CCString:create(isOpen),"isOpen")
    elseif action == "getIsSign" then
        local isSign =  self.state == 0 and "1" or "0"
        dict:setObject(CCString:create(isSign),"isSign")
    end
end
return ConferenceTournamentController

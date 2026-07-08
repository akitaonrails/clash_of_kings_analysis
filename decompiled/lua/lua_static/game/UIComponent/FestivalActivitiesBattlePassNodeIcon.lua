local FestivalActivitiesBattlePassNodeIcon = class("FestivalActivitiesBattlePassNodeIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function FestivalActivitiesBattlePassNodeIcon.create(nodeSize, contentSize)
    -- dump("FestivalActivitiesBattlePassNodeIcon.create-----------")
    local view = FestivalActivitiesBattlePassNodeIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then --设置view的尺寸属性
        return view
    end

    return false
end

function FestivalActivitiesBattlePassNodeIcon:initView(nodeSize, contentSize) --view初始化函数
    -- dump("FestivalActivitiesBattlePassNodeIcon.initView-----------")
    CCLoadSprite:call("loadDynamicResourceByName", "57394_face")    
    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("battlepassicon.png")
    local sf =  CCLoadSprite:call("getSF", "battlepassicon.png")
    if not sf then
        CCLoadSprite:call("doResourceByCommonIndex", 506, true)
        bg = CCLoadSprite:createSprite("ativity_icon_beiyong.png")
    end
 
    bg:setPosition(nodeSize.width * 0.5, nodeSize.height * 0.5)
    bg:setScale(0.9)
    local bg2 = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    bg2:setPosition(cc.p(nodeSize.width / 2, nodeSize.height / 2))
    self:addChild(bg2)
    self:addChild(bg)

    -- 红点 begin
    self.m_redDotNode = cc.Node:create()
    self.m_redDotNode:setPosition(cc.p(72, 72))
    self:addChild(self.m_redDotNode, 1)

    local redDotSprite = CCLoadSprite:call("createSprite", "mail_unread_Icon.png")
    redDotSprite:setScale(0.5)
    self.m_redDotNode:addChild(redDotSprite)
    self.m_redDotLabel = cc.Label:createWithSystemFont("", "Helvetica", 14, cc.size(0, 0))
    self.m_redDotNode:addChild(self.m_redDotLabel)
    self.m_redDotNode:setVisible(false)
    -- 红点 end
    self:setVisible(false) 
    self:checkVisible()  
    return true
end


function FestivalActivitiesBattlePassNodeIcon:checkVisible()
    if DynamicResourceController2:call("checkDynamicResource", "57394_face") ~= true then
        return false
    end
    
    if FunOpenController:isOpen(FUN_ICON_UI_Active) then        
        local sceneId = SceneController:call("getCurrentSceneId")
        local obj = ActivityController:call("getActObj", "57394")
        local nowtime = tonumber(GlobalData:call("getWorldTime"))  
        if obj then
            local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
            if nowtime >= sT and nowtime < eT then
                if (CCCommonUtilsForLua:call("isFunOpenByKey", "battlepass_new") or CCCommonUtilsForLua:isFunOpenByKey("battlepass_3level"))
                    and not isCrossServerNow() then
                    self:setVisible(true)
                    return true                              
                end
            end
        else
            return false
        end
    else
        return false
    end
end

function FestivalActivitiesBattlePassNodeIcon:checkLoadDynamicFile(ref)
    --有活动数据，但是没资源
    if ref then 
        local avatar_name = ref:getCString()
		local from = string.find("57394_face", avatar_name) 
        if avatar_name == "57394_face" or from == 1 then
            CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
            unregisterScriptObserver(self, MSG_DYNAMIC_DOWNLOAD_FINISH)
            self:checkVisible()
        end
    end
end

function FestivalActivitiesBattlePassNodeIcon:onEnter()
    registerScriptObserver(self, self.updateRedDot, "FestivalActivitiesBattlePassIconRedDot_refresh")
    registerScriptObserver(self, self.reqActivityData, "msg.activity.init")
    registerScriptObserver(self,self.checkLoadDynamicFile, MSG_DYNAMIC_DOWNLOAD_FINISH)
end
function FestivalActivitiesBattlePassNodeIcon:onExit()    
    unregisterScriptObserver(self, "FestivalActivitiesBattlePassIconRedDot_refresh")
    unregisterScriptObserver(self, "msg.activity.init")
    unregisterScriptObserver(self,MSG_DYNAMIC_DOWNLOAD_FINISH)
end

function FestivalActivitiesBattlePassNodeIcon:reqActivityData( )
    if self:checkVisible() then
        if CCCommonUtilsForLua:isFunOpenByKey("battlepass_3level") then
            require("game.activity.battlepass6.BattlePassController").getInstance():reqData()
        else
            local controller = require("game.activity.BattlePassNew.FestivalActivitiesBattlePassControllerNew").getInstance()
            controller:reqData("57394")
        end
    end
end

function FestivalActivitiesBattlePassNodeIcon:resetLuckyDayNode()
end

function FestivalActivitiesBattlePassNodeIcon:updateRedDot(dict)
    local data = dictToLuaTable(dict)
    if CCCommonUtilsForLua:isFunOpenByKey("battlepass_3level") then
        local controller = require("game.activity.battlepass6.BattlePassController").getInstance()
        local level = controller:getBattlePassLevel()
        self.m_redDotNode:setVisible((tonumber(data.finishTaskNum)> 0) and (30 ~= level))
    else
        self.m_redDotNode:setVisible(tonumber(data.finishTaskNum)> 0)
    end
    -- dump(data.finishTaskNum,"data.finishTaskNum---")
    self.m_redDotLabel:setString(data.finishTaskNum)
end
function FestivalActivitiesBattlePassNodeIcon:onSceneChanged(sceneId)
    self:checkVisible()
end

function FestivalActivitiesBattlePassNodeIcon:touchEvent()
    Dprint("FestivalActivitiesBattlePassNodeIcon:touchEvent")
    if DynamicResourceController2:call("checkDynamicResource", "57394_face") then
        if CCCommonUtilsForLua:isFunOpenByKey("battlepass_3level") then
            require("game.activity.battlepass6.BattlePassController").getInstance():openView()
        else
            local view = Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassView"):create("57394")
            PopupViewController:addPopupInView(view)
        end
    else
        -- 169633=该功能正在下载中，请稍候
    	CCCommonUtilsForLua:call("flyHint", "", "", getLang("169633"))
    end
	LogController:sendBiEvent("PressBattlePassIcon")
	LogController:sendUserBehaviorEvent("right", 1, "battlepass")
end

return FestivalActivitiesBattlePassNodeIcon

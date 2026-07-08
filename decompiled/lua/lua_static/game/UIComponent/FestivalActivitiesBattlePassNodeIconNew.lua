local FestivalActivitiesBattlePassNodeIconNew = class("FestivalActivitiesBattlePassNodeIconNew", Drequire("game.UIComponent.CommonTouchScaleNode"))

function FestivalActivitiesBattlePassNodeIconNew.create(nodeSize, contentSize)
    -- dump("FestivalActivitiesBattlePassNodeIconNew.create-----------")
    local view = FestivalActivitiesBattlePassNodeIconNew.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then --设置view的尺寸属性
        return view
    end

    return false
end

function FestivalActivitiesBattlePassNodeIconNew:initView(nodeSize, contentSize) --view初始化函数
    -- dump("FestivalActivitiesBattlePassNodeIconNew.initView-----------")  
    CCLoadSprite:call("loadDynamicResourceByName", "57753_face")    
    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("57753_rukou.png")
    local sf =  CCLoadSprite:call("getSF", "57753_rukou.png")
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


function FestivalActivitiesBattlePassNodeIconNew:checkVisible()
    if DynamicResourceController2:call("checkDynamicResource", "57753_face") ~= true then
        return false
    end
    
    if FunOpenController:isOpen(FUN_ICON_UI_Active) then        
        local sceneId = SceneController:call("getCurrentSceneId")
        local obj = ActivityController:call("getActObj", "57753")
        local nowtime = tonumber(GlobalData:call("getWorldTime"))  
        if obj then
            local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))
            if nowtime >= sT and nowtime < eT then
                if CCCommonUtilsForLua:isFunOpenByKey("lord_trial")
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

function FestivalActivitiesBattlePassNodeIconNew:checkLoadDynamicFile(ref)
    --有活动数据，但是没资源
    if ref then 
        local avatar_name = ref:getCString()
		local from = string.find("57753_face", avatar_name) 
        if avatar_name == "57753_face" or from == 1 then
            CCLoadSprite:call("loadDynamicResourceByName", "57753_face")
            unregisterScriptObserver(self, MSG_DYNAMIC_DOWNLOAD_FINISH)
            self:checkVisible()
        end
    end
end

function FestivalActivitiesBattlePassNodeIconNew:onEnter()
    gNotifierCenter:listen("BattlePassControllerNew_refreshRedDot", self.updateRedDot, self)
    registerScriptObserver(self, self.reqActivityData, "msg.activity.init")
    registerScriptObserver(self,self.checkLoadDynamicFile, MSG_DYNAMIC_DOWNLOAD_FINISH)
end
function FestivalActivitiesBattlePassNodeIconNew:onExit()    
    gNotifierCenter:ignore("BattlePassControllerNew_refreshRedDot", self.updateRedDot, self)
    unregisterScriptObserver(self, "msg.activity.init")
    unregisterScriptObserver(self,MSG_DYNAMIC_DOWNLOAD_FINISH)
end

function FestivalActivitiesBattlePassNodeIconNew:reqActivityData()
    if self:checkVisible() then
        require("game.activity.battlepass6.BattlePassControllerNew").getInstance():reqActivityDataForRedDot()
    end
end

function FestivalActivitiesBattlePassNodeIconNew:resetLuckyDayNode()
end

function FestivalActivitiesBattlePassNodeIconNew:updateRedDot(num)
    self.m_redDotLabel:setString(tostring(num))
    self.m_redDotNode:setVisible(num > 0)
end
function FestivalActivitiesBattlePassNodeIconNew:onSceneChanged(sceneId)
    self:checkVisible()
end

function FestivalActivitiesBattlePassNodeIconNew:touchEvent()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    Dprint("FestivalActivitiesBattlePassNodeIconNew:touchEvent")
    if DynamicResourceController2:call("checkDynamicResource", "57753_face") then
        if CCCommonUtilsForLua:isFunOpenByKey("battlepass_3level") then
            require("game.activity.battlepass6.BattlePassControllerNew").getInstance():reqOpenView()
        else
            local view = Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassView"):create("57753")
            PopupViewController:addPopupInView(view)
        end
    else
        -- 169633=该功能正在下载中，请稍候
    	CCCommonUtilsForLua:call("flyHint", "", "", getLang("169633"))
    end
	LogController:sendBiEvent("PressBattlePassIcon")
	LogController:sendUserBehaviorEvent("right", 1, "battlepass")
end

return FestivalActivitiesBattlePassNodeIconNew

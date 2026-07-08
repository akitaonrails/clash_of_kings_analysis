UiCompoentControoller = {}

UiCompoentControoller.layer = nil

UiCompoentControoller.kingdomBattleTeamUid = ""
UiCompoentControoller.kingdomBattleTeamServerId = ""
UiCompoentControoller.kingdomBattleTeamEndTime = 0
UiCompoentControoller.skyBattleTeamEndTime = 0
UiCompoentControoller.skyBattleCarEndTime = 0
UiCompoentControoller.rightDownBtnsPosY = 0
UiCompoentControoller.massType = 0
UiCompoentControoller.startGuide = false
function UiCompoentControoller.create(dict)
    if tolua.cast(UiCompoentControoller.layer, "layer") then
        UiCompoentControoller.layer:removeFromParent()
    end

    local UiCompoentLayer = require("game.CommonPopup.UiCompoentLuaLayer"):create(dict)
    if UiCompoentLayer then
        UiCompoentControoller.layer = UiCompoentLayer
        return UiCompoentLayer
    end
end

function UiCompoentControoller.exit()
    if UiCompoentControoller.layer then
        UiCompoentControoller.layer = nil
    end
end

function UiCompoentControoller.getCompoentLayer()
    if tolua.cast(UiCompoentControoller.layer, "cc.Layer") then
        return UiCompoentControoller.layer
    end
end

function UiCompoentControoller.setInitData()
    -- 用于数据是否初始化完成的判断
    UiCompoentControoller.hasInitData = true
    if UiCompoentControoller.layer and UiCompoentControoller.layer.initData then
        UiCompoentControoller.layer:initData()
    end
end

function UiCompoentControoller.checkHasInitData()
    return UiCompoentControoller.hasInitData
end

function UiCompoentControoller.purge()
    UiCompoentControoller.layer = nil
    UiCompoentControoller.hasInitData = false
    UiCompoentControoller.kingdomBattleTeamUid = ""
    UiCompoentControoller.kingdomBattleTeamServerId = ""
    UiCompoentControoller.kingdomBattleTeamEndTime = 0
    UiCompoentControoller.skyBattleTeamEndTime = 0
    UiCompoentControoller.skyBattleCarEndTime = 0
    UiCompoentControoller.rightDownBtnsPosY = 0
    UiCompoentControoller.massType = 0
    UiCompoentControoller.startGuide = false
end

function UiCompoentControoller.getGuideNodeByKey( key )
    if UiCompoentControoller.layer then
        return UiCompoentControoller.layer:getGuideNodeByKey( key )
    end
    return nil
end

function UiCompoentControoller.kingdomBattleTeam(dict)
    if dict then
        if dict.kingdomBattleTeamUid then
            UiCompoentControoller.kingdomBattleTeamUid = dict.kingdomBattleTeamUid
        end
        if dict.kingdomBattleTeamServerId then
            UiCompoentControoller.kingdomBattleTeamServerId = dict.kingdomBattleTeamServerId
        end
        if dict.kingdomBattleTeamEndTime then
            UiCompoentControoller.kingdomBattleTeamEndTime = tonumber(dict.kingdomBattleTeamEndTime)/1000
        end
        UiCompoentControoller.massType = 1
        UiCompoentControoller.tryAddKingdomMassNode()
    end
end

function UiCompoentControoller.initCampBattleTeam(dict)
    --王国集结和阵营集结互斥
    local campTeamInfo = dict:objectForKey("campTeamInfo")
    if campTeamInfo ~= nil then
    	local tbl = dictToLuaTable(campTeamInfo)
        UiCompoentControoller.campBattleTeam(tbl)
    end
end

function UiCompoentControoller.campBattleTeam(tbl)
    if tbl then
        local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
        if skyController:isSkyBattlefield() then 
            
           -- UiCompoentControoller.SkyMassNodeShow()
        else
            if tbl.campBattleTeamUid then
                UiCompoentControoller.kingdomBattleTeamUid = tbl.campBattleTeamUid
            end
            if tbl.campId then
                UiCompoentControoller.kingdomBattleTeamServerId = tbl.attackServerId
            end
            if tbl.waitTime then
                UiCompoentControoller.kingdomBattleTeamEndTime = tonumber(tbl.waitTime)/1000
            end
            UiCompoentControoller.massType = 3
            UiCompoentControoller.tryAddKingdomMassNode()
        end 
       
    end
end


function UiCompoentControoller.SkyMassNodeShow(isShow)

    gNotifierCenter:trigger("SkyCampWarMassNodeIcon_view",true)

end

function UiCompoentControoller.NewAllianceBossMassNodeShow(isShow)

    gNotifierCenter:trigger("NewAllianceBossWarMassIcon_view",true)

end

function UiCompoentControoller.tryAddKingdomMassNode()
    if UiCompoentControoller.kingdomBattleTeamEndTime > 0 then
        local _icon_cfg = {iconName = "game.UIComponent.KingdomMassNodeIcon", iconType = 7, order = 2 , scene = 'rightDown'} --王国集结
        UiCompoentControoller.getIconEvent():emit({icon_cfg = _icon_cfg, eventType = "create"}) 
    end
end

function UiCompoentControoller.tryAddThemeMonthIcon( tbl )
    local r = ThemeMonthControllerInst:getIconComponent()
    if r then
        table.insert(tbl,r)
    end
end

function UiCompoentControoller.getIconEvent(  )
    local self = UiCompoentControoller

    local ev = self.m_iconEvent
    if not ev then
        ev = utils.getEventClass(  ):create()
        self.m_iconEvent = ev
    end

    return ev
end
--------------------------UiCompoent 引导相关-------------------------------------
--父节点 图片节点  红点节点

--父节点添加锁 图片节点变灰色 红点隐藏
local UIGuideNode = {
    ["home"] = {"m_pNodeHome","m_world","","world","139503","m_pNodeGuide1"},
    ["actvivty"] = {"m_questMainNode","m_dailySpr","m_questTipNode","Common666_icon_renwu","182249","m_pNodeGuide2"},
    ["bag"] = {"m_storeMainNode","m_store","","Common666_icon_wupin","102160","m_pNodeGuide3"},
    ["mail"] = {"m_mailMainNode","m_mailBG","m_mailTipNode","Common666_icon_youjian","101205","m_pNodeGuide4"},
    ["alliance"] = {"m_allianceNode","m_alliance","m_allianceShareTip","Common666_icon_lianmeng","105602","m_pNodeGuide5"},
}

local CityLevelAndGuideNode = {
    ["home"] = 0,
    ["actvivty"] = 2,
    ["bag"] = 3,
    ["mail"] = 3,
    ["alliance"] = 0,
}


local special_building_unlock = {
    {level = 4 ,pic = "club",name = "102375"}, --这个建筑是酒馆
    {level = 5 ,pic = "dragon_head1",name = "164555"}, --这个建筑是龙穴
}
-- local ccud = cc.UserDefault:getInstance()

function UiCompoentControoller.getDragonUnLockLevel(  ) 
     local level  =   special_building_unlock[2].level
     if level ==  nil  then
        level = 5
     end
     return level
end 
-- 	ccud:setIntegerForKey("cn_force_pl", 1)
-- 	ccud:flush()
function UiCompoentControoller.setGuidLockNode(  ) --根据主堡等级添加锁
    
    if not CCCommonUtilsForLua:isFunOpenByKey("unlock_feature_2026") then  --开始解锁的时候要检测
        return
    end 

    local minCityLevel = FunBuildController:call("getMainCityLv")
    
    for k,v in pairs(CityLevelAndGuideNode) do
          local gArrs  = UIGuideNode[k]
        local parent = UIComponent:call("getNodeByIndex", gArrs[1]) 
        local spriteBg = UIComponent:call("getNodeByIndex", gArrs[2]) 
        local red_point = UIComponent:call("getNodeByIndex", gArrs[3]) 

        if v > minCityLevel then --锁定
          
            
            if parent then 
                local locks = parent:getChildByTag(999)
                if not locks then 
                    local lockSpr = CCLoadSprite:createSprite("Common666_ICON_suo01.png")
                    lockSpr:setTag(999)
                    parent :addChild(lockSpr)
                end 
               
            end 

            if spriteBg then 
                CCCommonUtilsForLua:call("setSpriteGray", spriteBg, true)
            end 

            if red_point then 
                red_point :setVisible(false)
            end 
        else 
               local locks = parent:getChildByTag(999)
               if locks then 
                locks:setVisible(false)
                locks:removeFromParentAndCleanup(true)
               end  

                if spriteBg then 
                    CCCommonUtilsForLua:call("setSpriteGray", spriteBg, false)
                end 

                if red_point then 
                    red_point :setVisible(true)
                end 
        end 
    end
end 

function UiCompoentControoller.checkGuideOpen( key ) --检测是否课解锁,并执行解锁流程
    
    local minCityLevel = FunBuildController:call("getMainCityLv")
    local guideLevel = CityLevelAndGuideNode[key]
    return guideLevel  > minCityLevel,guideLevel
end 


function UiCompoentControoller.checkOpenGuideLevel(buildingId)
    buildingId = buildingId or FUN_BUILD_MAIN_CITY_ID
    return BuildingUnlockFeatureController:getInstance():getBuildingGuideId(buildingId)
end

function UiCompoentControoller.getMainCityFirstGuideId()
    local mainCityTableId = math.floor(FUN_BUILD_MAIN_CITY_ID / 1000)
    return BuildingUnlockFeatureController:getInstance():getGuideIdByLevel(mainCityTableId, 1)
end
function UiCompoentControoller.checkOpenByLevel(  ) --检测是否课解锁,并执行解锁流程
     
    local minCityLevel = FunBuildController:call("getMainCityLv")
    local  openGuideKey = {}
    for k,v in pairs(CityLevelAndGuideNode) do

        if minCityLevel == v then  --这里先catch住 看看有没有弹框
            openGuideKey[ #openGuideKey +1] = UIGuideNode[k]
        end 
    end 
    
     if #openGuideKey > 0 then 
         return openGuideKey
     end 

     return nil 

  
end 


-- startPos: 起点坐标，bezierConfig: cc.BezierTo 需要的 { controlPoint_1, controlPoint_2, endPosition }
function UiCompoentControoller.createParticle(node, startPos, bezierConfig, callBack)

    local particleNode = cc.Node:create()
    particleNode:setPosition(startPos)
    node:addChild(particleNode)
    
    

    local particle = ParticleController:call("createParticle", "maoxiandao_lizi_02")
   -- local particle1 =ParticleController:call("createParticle", "maoxiandao_lizi_02liang")
    
    if particle then 
        particleNode:addChild(particle)
        particle:setPositionType(0)
    end 
    -- if particle1 then 
    --     particleNode:addChild(particle1)
    --     particle1:setPositionType(0)
    -- end 
    local forward = cc.BezierTo:create(0.8, bezierConfig)
    forward = tolua.cast(forward, "cc.ActionInterval")
    particleNode:runAction(cc.Sequence:create(forward, cc.CallFunc:create(function ()
       if particle and particle:getParent() then
           particle:getParent():removeChild(particle)
       end
       if callBack then 
           callBack()
       end 
    end), cc.RemoveSelf:create()))
end

function UiCompoentControoller.openLockAction( openGuideKey  ) --执行解锁动画操作
     
        if #openGuideKey > 0 then 

          local parent = UIComponent:call("getNodeByIndex", "m_rootNode") 
          local startNode = UIComponent:call("getNodeByIndex", "m_pNodeGuideStart") 
          local startX,startY = startNode:getPosition()

          local gArrs  = openGuideKey[1]
          local endParent = UIComponent:call("getNodeByIndex", gArrs[6])
        --   local tmp =  endParent:convertToWorldSpace(ccp(0,0))
          local endX,endY = endParent:getPosition()
          local endPos = ccp(endX,endY)
         
           
           local callBack = function ()
                UiCompoentControoller.setGuidLockNode(  )
           end
          local points, bezierConfig = utils.calculateCurvedBezier(ccp(startX,startY), ccp(endPos.x,endPos.y), 3, 2)
          UiCompoentControoller.createParticle(parent, points[1], bezierConfig, callBack)
     end 

end 

function UiCompoentControoller.checkSpecialBuildingUnlock(  )  
      local arr = nil 
      local minCityLevel = FunBuildController:call("getMainCityLv")
      for _,v in ipairs(special_building_unlock) do
          if minCityLevel ==  v.level then
            if arr == nil then
                arr = {}
            end
             arr[#arr +1] = v
          end 
      end 
      return arr
end 

function UiCompoentControoller.setFunLockNode( str )
    local arr = string.split(str, "|")
     CityLevelAndGuideNode["home"] = tonumber(arr[1]) or 0
     CityLevelAndGuideNode["actvivty"] = tonumber(arr[2]) or 0
     CityLevelAndGuideNode["bag"] = tonumber(arr[3]) or 0
     CityLevelAndGuideNode["mail"] = tonumber(arr[4]) or 0
     CityLevelAndGuideNode["alliance"] = tonumber(arr[5]) or 0
    
      special_building_unlock[1].level = tonumber(arr[6]) or 0
      special_building_unlock[2].level = tonumber(arr[7]) or 0
end 
function UiCompoentControoller.pop_statGuide()
    
    if not CCCommonUtilsForLua:isFunOpenByKey("new_player_guide_2026") then
        return
    end
    
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local level  = playerInfo:getProperty("level")
    local exp = playerInfo:getProperty("exp")
    if level == 1 and exp == 0 then
        local guideId = UiCompoentControoller.getMainCityFirstGuideId()
        if guideId then
            LuaScriptGuideController:getInstance():push(guideId)
        end
    end
end 
function UiCompoentControoller.statGuide()
    
     if not CCCommonUtilsForLua:isFunOpenByKey("new_player_guide_2026") then
        return
    end
    if UiCompoentControoller.startGuide then
        return
    end
    local Guide_Fake = cc.UserDefault:getInstance():getStringForKey("Guide_Fake", "")
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local level  = playerInfo:getProperty("level")
    local exp = playerInfo:getProperty("exp")
    if  not  CCCommonUtilsForLua:isFunOpenByKey("new_user_process_order") 
        and  (Guide_Fake == "" or Guide_Fake == "start_1") 
        and   level == 1 and exp == 0 then
        local guideId = UiCompoentControoller.getMainCityFirstGuideId()
        if guideId then
            UiCompoentControoller.startGuide = true
            LuaScriptGuideController:getInstance():push(guideId)
        end
    end
end

----------------------------------------------------------------
-- 脚本引导期间主界面 UIComponent 热区触摸策略（后续可迁至 luaxml / 独立配表）
-- hintType 与 C++ UIComponent::onTouchEnded 中 hintType 一致
----------------------------------------------------------------
UiCompoentControoller.MAIN_UI_HINT_TYPE = {
    MAIL       = 2,
    CHAT       = 6,
    FACE       = 7,
    DAILY      = 8,
    HOME_WORLD = 14,
    BAG        = 16,
    ALLIANCE   = 17,
    QUEST_TIP  = 20,
}

--[[
  defaultBlockSet: 引导进行中默认禁止点击的热区
  perGuideAllow: [引导策略 key] = { 允许点击的 hint，可写 MAIN_UI_HINT_TYPE 名或数字 }
  引导 key：一般为 push(eventName)；若只走 runScript 则为 "group:scriptId"（或由 setNextRunTouchPolicyKey 指定）
]]
UiCompoentControoller.scriptGuideMainUiTouchPolicy = {
    defaultBlockSet = {
        [2]  = true, -- MAIL
        [6]  = true, -- CHAT
        [7]  = true, -- FACE
        [8]  = true, -- DAILY
        [14] = true, -- HOME_WORLD
        [16] = true, -- BAG
        [17] = true, -- ALLIANCE
        [20] = true, -- QUEST_TIP
    },
    perGuideAllow = {
        -- 示例：某事件下允许点任务条
        -- ["54073572"] = { "QUEST_TIP" },
        -- 示例：允许回城/世界
        -- ["build_level_up"] = { "HOME_WORLD", 16 },
    },
}

function UiCompoentControoller._hintTypeFromPolicyToken(h)
    if type(h) == "number" then
        return h
    end
    if type(h) == "string" then
        local byName = UiCompoentControoller.MAIN_UI_HINT_TYPE[h]
        if byName then
            return byName
        end
        return tonumber(h)
    end
    return nil
end

---@return boolean 是否拦截本次点击
function UiCompoentControoller.shouldBlockMainUiTouchInScriptGuide(hintType, guideKey)
    local policy = UiCompoentControoller.scriptGuideMainUiTouchPolicy
    if not hintType or not policy.defaultBlockSet[hintType] then
        return false
    end
    if guideKey == nil or guideKey == "" then
        return true
    end
    local allowList = policy.perGuideAllow[guideKey]
    if allowList == nil then
        return true
    end
    for _, token in ipairs(allowList) do
        if UiCompoentControoller._hintTypeFromPolicyToken(token) == hintType then
            return false
        end
    end
    return true
end

function UiCompoentControoller.fireGuideEvent(dict, newKey)
     
    local tbl = dictToLuaTable(dict)
    if newKey == "check" then
        local isOpen ,level= UiCompoentControoller.checkGuideOpen(tbl.guideKey)
        local show = isOpen and "1" or "0"
        if isOpen then 
           CCCommonUtilsForLua:call("flyHint", "", "", getLang("101603",level))
        end 
        dict:setObject(CCString:create(show), "show")
    elseif newKey == "shouldBlockTouchInScriptGuide" then
        local ht = tonumber(tbl.hintType)
        if not LuaScriptGuideController:getInstance():isGuideInProgress() then
            dict:setObject(CCString:create("0"), "block")
        else
            local gkey = LuaScriptGuideController:getInstance():getUiTouchGuideKey()
            local block = UiCompoentControoller.shouldBlockMainUiTouchInScriptGuide(ht, gkey)
            dict:setObject(CCString:create(block and "1" or "0"), "block")
        end
    elseif newKey == "onSceneContainerKeyBackClicked" then
        CCSafeNotificationCenter:postNotification("msg.notify.sceneContainer.keyBackClicked")
    elseif newKey == "shouldBlockBackKeyInScriptGuide" then
        local block = LuaScriptGuideController:getInstance():isGuideInProgress()
        dict:setObject(CCString:create(block and "1" or "0"), "block")
    elseif newKey == "isGuideInProgress" then
        -- 独立判断"是否在引导中"，供 C++ 侧（如章节任务小手动画）做 early-return。
        -- 如需临时跳过该判断（例如线上紧急关闭），直接令 inGuide = false 即可。
        local ok, inGuide = pcall(function()
            return LuaScriptGuideController:getInstance():isGuideInProgress()
        end)
        local block = (ok and inGuide) and true or false
        dict:setObject(CCString:create(block and "1" or "0"), "block")
    elseif newKey == "startGuide" then
        UiCompoentControoller.statGuide()
    elseif newKey == "unlock_fun_city_lv" then
       local unlock_fun_city_lv = tbl.unlock_fun_city_lv
       if unlock_fun_city_lv  and unlock_fun_city_lv ~= "" then
           UiCompoentControoller.setFunLockNode(unlock_fun_city_lv)
       end  
    elseif newKey == "onHideShadow" then
      
    elseif newKey == "getGuideNode" then
        
    elseif newKey == "setPosition" then
      
    end
end


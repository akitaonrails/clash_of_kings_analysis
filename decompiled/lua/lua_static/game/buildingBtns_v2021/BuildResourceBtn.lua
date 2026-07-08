--[[
    资源田基类
    BuildResourceBtn
]]

local BuildResourceBtn = class("BuildResourceBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

local BoostTool = {
    [WorldResourceType.Wood] = 200027,
    [WorldResourceType.Food] = 200028,
    [WorldResourceType.Iron] = 200029,
    [WorldResourceType.Stone] = 200030,
}

function BuildResourceBtn:ctor(param)
    BuildResourceBtn.super.ctor(self, param)
end

-- 收集按钮 资源田，包含科研石
function BuildResourceBtn:addCollectBtn(resType)
    -- 102292=收集
    local btnIcon = ""
    if self.buildType == FUN_BUILD_SCIENCESTONE then
        local itemId = FunBuildController:call("getScienceStoneOutId")
        btnIcon = CCCommonUtilsForLua:call("getIcon", CC_ITOA(itemId))
    else
        btnIcon = CCCommonUtilsForLua:call("getResourceIconByType", resType)
    end
    self:addBtn({
        icon = btnIcon,
        text = "102292",    --102292=收集
        btnKey = "collect",
        needGuide = true,
        callback = function()
            self:hideSelf()
            local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
            if buildInfo then
                local itemId = buildInfo:getProperty("itemId")
                if self.buildType == FUN_BUILD_SCIENCESTONE then
                    if FunBuildController:call("canShowScienceStoneOutPut", itemId) then
                        FunBuildController:call("startGetScienceStone", itemId)
                    else
                        -- 167075=领主大人，暂时没有科研石可以领取
                        CCCommonUtilsForLua:call("flyHint", "", "", _lang("167075"));
                    end
                else
                    FunBuildController:call("startGetFunBuildProduct", buildInfo:getProperty("itemId"))
                    LogController:sendUserBehaviorEvent("building", 2, CC_ITOA(self.buildType), "collect")
                end
            end
        end
    })
end

-- 提速按钮 资源田，包含科研石
function BuildResourceBtn:addBoostBtn(resType)
    local isShowResAcc = true
    -- if isFunOpenByKey("functionopen") then
    --     local dict = CCDictionary:create()
    --     dict:setObject(CCString:create("fun_resAcc"), "keys")
    --     FunOpenController:fireEventRef("isShow", dict)
    --     if dict:objectForKey("fun_resAccvalue") then
    --         isShowResAcc = dict:valueForKey("fun_resAccvalue"):intValue() >= 0
    --     end
    -- end

    if isShowResAcc then
        local function onClickBoostBtn()
            self:hideSelf()
            if isShowResAcc then
                -- if isFunOpenByKey("functionopen") then
                --     local dict = CCDictionary:create()
                --     dict:setObject(CCString:create("fun_resAcc"), "keys")
                --     dict:setObject(CCString:create("1"), "hint")
                --     FunOpenController:fireEventRef("isUnlock", dict)
                --     if dict:objectForKey("fun_resAccvalue") then
                --         if dict:valueForKey("fun_resAccvalue"):intValue() <= 0 then
                --             return
                --         end
                --     end
                -- end

                local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
                local effectTime = buildInfo:getProperty("effectTime")
                local gapTime = effectTime - getWorldTime()
                if gapTime <= 0 then
                    local tips = ""
                    if self.buildType == FUN_BUILD_SCIENCESTONE then
                        local itemId = FunBuildController:call("getScienceStoneOutId")
                        local tempStr = CCCommonUtilsForLua:getPropByIdGroup("goods", CC_ITOA(itemId), "name")
                        tips = getLang("102294", getLang(tempStr))
                    else
                        tips = getLang("102294", CCCommonUtilsForLua:call("getResourceNameByType", resType))
                    end

                    local gold = atoi(buildInfo:getProperty("para")[3])
    
                    local function yesUseIncreated()
                        if not buildInfo then
                            return
                        end
                        
                        if buildInfo:getProperty("type") == FUN_BUILD_SCIENCESTONE and isFunOpenByKey("saga_workshop_speed") == false then
                            -- 169042=该功能暂未开启，敬请期待
                            CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
                        else
                            buildInfo:setProperty("effectTime", getWorldTime()+24*60*60-1)
                            CCCommonUtilsForLua:call("sendBuildingAddOutPutCmd", buildInfo:getProperty("uuid"), self.buildKey)
                            CCSafeNotificationCenter:postNotification(MSG_BUILD_FUNCTION_EFFECT, CCInteger:create(self.buildKey))
                        end
                    end

                    YesNoDialog:call("showButtonAndGold", tips, cc.CallFunc:create(yesUseIncreated), getLang("confirm"), gold)
                    LogController:sendUserBehaviorEvent("building", 2, CC_ITOA(self.buildType), "accelerate")
                end
            end
        end

    
        local btnIcon = "icon_jiasu.png"
        local btnTitle = "102293"   -- 102293=提速
        local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
        local effectTime = buildInfo:getProperty("effectTime")
        local gapTime = effectTime - getWorldTime()
        local useOriginText = false
        local iconGray = false
        local normalState = gapTime <= 0
        local iconSize = 62
        
        if normalState then
            btnTitle = ""   -- 102293=提速
        else
            iconGray = true
            local timeLeft = CCCommonUtilsForLua:call("changeTimeAddUnit", gapTime)
            btnTitle = getLang("102291").."\n"..timeLeft -- 102291=提速还剩下
            useOriginText = true
            iconSize = 90
        end

        -- 提速按钮
        self:addBtn({
            icon = btnIcon,
            iconSize = iconSize,
            iconGray = iconGray,
            text = btnTitle,
            useOriginText = useOriginText,
            btnKey = "boost",
            callback = function()
                onClickBoostBtn()
            end,
            afterCreateCall = function(btnNode)
                if btnNode then
                    local gold = buildInfo:getProperty("para")[3]
                    local goldLabel = CCLabelIF:call("create1", gold)
                    goldLabel:call("setFontSize", 20)
                    goldLabel:call("setAnchorPoint",ccp(1, 0.5))
                    goldLabel:call("setHorizontalAlignment", cc.TEXT_ALIGNMENT_RIGHT)
                    goldLabel:setPosition(cc.p(0, 45))
                    btnNode:addChild(goldLabel)
        
                    local sprite = CCLoadSprite:createSprite("ui_gold.png")
                    sprite:setScale(0.7)
                    sprite:setPosition(cc.p(15, 45))
                    btnNode:addChild(sprite)

                    if normalState then
                        local k6 = FunBuildController:call("getInstance"):getProperty("building_base_k6")
                        local increasedTime = CCCommonUtilsForLua:call("changeTimeAddUnit", atoi(k6))
                        local txt =  table.concat({'<s 20><c FFFFFFFF>',getLang('102293'),'<s 20><c 75E89AFF>',increasedTime})
                        local timeLabel = IFHyperlinkText:call("create",txt,cc.size(105,0), true, false)
                        timeLabel:setAnchorPoint(cc.p(0.5, 0.5))
                        timeLabel:setPosition(cc.p(0, -60))
                        btnNode:addChild(timeLabel)
                    end
                end
            end
        })
    end
end

-- 道具提速按钮 资源田，包含科研石
function BuildResourceBtn:addBoostByToolBtn(resType)
    local toolId = BoostTool[resType]
    if self.buildType == FUN_BUILD_SCIENCESTONE and isFunOpenByKey("saga_workshop_speed") then
        toolId = 211189
    end

    if not toolId then
        return
    end

    local toolInfo = ToolController:call("getToolInfoByIdForLua", toolId)
    if toolInfo:call("getCNT") <= 0 and not isFunOpenByKey("speedup_new") then
        return
    end
    
    local icon = CCCommonUtilsForLua:call("getIcon", CC_ITOA(toolId))
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 90, true)

    local function onClickBoostBtn()
        self:hideSelf()

        if toolInfo:call("getCNT") <= 0 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198")) -- 102198=道具不足
            return
        end
        
        local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
        local effectTime = buildInfo:getProperty("effectTime")
        local gapTime = effectTime - getWorldTime()
        if gapTime > 0 then
            return
        end

        if self.buildType == FUN_BUILD_SCIENCESTONE and not isFunOpenByKey("saga_workshop_speed") then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042")) -- 169042=该功能暂未开启，敬请期待
        else
            buildInfo:setProperty("effectTime", getWorldTime()+86399) -- 24*60*60-1
            CCCommonUtilsForLua:call("sendBuildingAddOutPutCmd", buildInfo:getProperty("uuid"), self.buildKey, toolInfo:getProperty("uuid"))
            CCSafeNotificationCenter:postNotification(MSG_BUILD_FUNCTION_EFFECT, CCInteger:create(self.buildKey))

            toolInfo:call("setCNT", toolInfo:call("getCNT") - 1)
            CCCommonUtilsForLua:call("flyHintWithDefault", CCCommonUtilsForLua:call("getIcon", tostring(toolId)), "", getLang("104909", toolInfo:call("getName")))
            LogController:sendUserBehaviorEvent("building", 2, CC_ITOA(self.buildType), "accelerate")
        end
    end

    local btnIcon = "icon_jiasu.png"
    local btnTitle = "102293"   -- 102293=提速
    local buildInfo = FunBuildController:call("getFunbuildForLua", self.buildKey)
    local effectTime = buildInfo:getProperty("effectTime")
    local gapTime = effectTime - getWorldTime()
    local useOriginText = false
    local iconGray = false
    local normalState = gapTime <= 0
    
    if normalState then
        btnTitle = ""
        btnIcon = CCCommonUtilsForLua:call("getIcon", tostring(toolId))
    else
        iconGray = true
        local timeLeft = CCCommonUtilsForLua:call("changeTimeAddUnit", gapTime)
        btnTitle = getLang("102291").."\n"..timeLeft -- 102291=提速还剩下
        useOriginText = true
    end

    -- 提速按钮
    self:addBtn({
        icon = btnIcon,
        iconSize = 90,
        iconGray = iconGray,
        text = btnTitle,
        useOriginText = useOriginText,
        btnKey = "boostTool",
        callback = function()
            onClickBoostBtn()
        end,
        afterCreateCall = function(btnNode)
            if normalState and btnNode then
                local toolLabel = CCLabelIF:call("create1", getLang("104907", toolInfo:call("getCNT"))) -- 104907=拥有：{0}
                toolLabel:call("setFontSize", 20)
                toolLabel:call("setAnchorPoint",ccp(0.5, 0.5))
                toolLabel:call("setHorizontalAlignment", cc.TEXT_ALIGNMENT_CENTER)
                toolLabel:setPosition(cc.p(0, 60))
                btnNode:addChild(toolLabel)

                local k6 = FunBuildController:call("getInstance"):getProperty("building_base_k6")
                local increasedTime = CCCommonUtilsForLua:call("changeTimeAddUnit", atoi(k6))
                local txt =  table.concat({'<s 20><c FFFFFFFF>',getLang('102293'),'<s 20><c 75E89AFF>',increasedTime})
                local timeLabel = IFHyperlinkText:call("create",txt,cc.size(105,0), true, false)
                timeLabel:setAnchorPoint(cc.p(0.5, 0.5))
                timeLabel:setPosition(cc.p(0, -60))
                btnNode:addChild(timeLabel)
            end
        end
    })
end

return BuildResourceBtn
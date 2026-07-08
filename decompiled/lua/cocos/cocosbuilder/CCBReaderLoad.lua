if nil == cc.CCBReader then
    return
end

ccb = ccb or {}

--MM: 2016.12.18 ADD 有的按钮需要关注其他事件（如down/outside/canel等），这里只注册了up_inside事件，并不够用。添加4号参数，一个vec<int>，注册其他事件。由于当前游戏机制下，controlbutton是直接触发事件，请慎重使用这个4号参数！
--MM: 2017.03.23 ADD conSize用来制作HD适配，由ELEX编辑器的流程去触发。
-- owner1 接变量的表
-- owner2 接按钮处理时间的表
function CCBReaderLoad2(strFilePath,proxy, owner1, owner2, vecTable, conSize)
    -- MyPrint('CCBReaderLoad2', strFilePath)
    if nil == proxy then
        return nil
    end

    local ccbReader = proxy:createCCBReader()
    local node = nil
    if conSize == nil then
        if getIsLowView() then
            conSize = cc.size(640, 1136)
        end
    end
    if conSize then
        node = ccbReader:load(strFilePath, nil, conSize)
    else
        node = ccbReader:load(strFilePath)
    end

    local rootName  = "" 
    --owner set in readCCBFromFile is proxy
    -- 函数名
    if nil ~= owner2 then
        --Callbacks
        local ownerCallbackNames = ccbReader:getOwnerCallbackNames() 
        local ownerCallbackNodes = ccbReader:getOwnerCallbackNodes()
        local ownerCallbackControlEvents = ccbReader:getOwnerCallbackControlEvents()
        local i = 1
        --MM: both table and userdata shall be supported
        local moreEvents = 0
        if vecTable ~= nil then
            for i = 1, #vecTable, 1 do
                moreEvents = moreEvents + vecTable[i]
            end
        end
        for i = 1,table.getn(ownerCallbackNames) do
            local callbackName =  ownerCallbackNames[i]
            -- print("ccbreader: i=", i, ", callbackName =", callbackName, ", type(owner2)=", type(owner2), ", events=", ownerCallbackControlEvents[i])
            local callbackNode =  tolua.cast(ownerCallbackNodes[i],"cc.Node")
            if type(owner2) == "table" then
                if "function" == type(owner2[callbackName]) then
                    local function nodeCallBack(event, ref) --int/ref*
                        owner2[callbackName](owner2, event, ref)
                    end
                    proxy:setCallback(callbackNode, nodeCallBack, ownerCallbackControlEvents[i] + moreEvents)
                    -- proxy:setCallback(callbackNode, owner2[callbackName], ownerCallbackControlEvents[i] + moreEvents)
                else
                    print("Warning: Cannot find owner's lua function:" .. ":" .. callbackName .. " for owner2Var selector")
                end
            else
                if "function" == type(owner2[callbackName]) then
                    local function nodeCallBack(event, ref) --int/ref*
                        owner2[callbackName](owner2, event, ref)
                    end
                    proxy:setCallback(callbackNode, nodeCallBack, ownerCallbackControlEvents[i] + moreEvents)
                else
                    print("Warning!!!!!!!!!!!!!!!!!!!: Cannot find owner's lua function:" .. ":" .. callbackName .. " for ownerVar selector")
                end
            end

        end
    end

    -- 接ccb的变量
    if nil ~= owner1 then
        --Variables
        local ownerOutletNames = ccbReader:getOwnerOutletNames() 
        local ownerOutletNodes = ccbReader:getOwnerOutletNodes()

        for i = 1, table.getn(ownerOutletNames) do
            local outletName = ownerOutletNames[i]
            local outletType = proxy:getNodeTypeName(ownerOutletNodes[i])
            if outletType == "No Support" then
                outletType = "cc.Node"
            end
            local outletNode = tolua.cast(ownerOutletNodes[i], outletType)
            owner1[outletName] = outletNode
            -- print("ccbreader: index/outletName/outletType/outletNode = ", i, outletName, outletType, outletNode)
        end

    end

    local nodesWithAnimationManagers = ccbReader:getNodesWithAnimationManagers()
    local animationManagersForNodes  = ccbReader:getAnimationManagersForNodes()

    for i = 1 , table.getn(nodesWithAnimationManagers) do
        local innerNode = tolua.cast(nodesWithAnimationManagers[i], "cc.Node")
        local animationManager = tolua.cast(animationManagersForNodes[i], "cc.CCBAnimationManager")
        local documentControllerName = animationManager:getDocumentControllerName()
        if "" == documentControllerName then
            
        end
        if nil ~=  ccb[documentControllerName] then
            ccb[documentControllerName]["mAnimationManager"] = animationManager
        end
        
        --Callbacks
        local documentCallbackNames = animationManager:getDocumentCallbackNames()
        local documentCallbackNodes = animationManager:getDocumentCallbackNodes()
        local documentCallbackControlEvents = animationManager:getDocumentCallbackControlEvents()

        for i = 1,table.getn(documentCallbackNames) do
            local callbackName = documentCallbackNames[i]
            local callbackNode = tolua.cast(documentCallbackNodes[i],"cc.Node")
            if "" ~= documentControllerName and nil ~= ccb[documentControllerName] then
                if "function" == type(ccb[documentControllerName][callbackName]) then
                    proxy:setCallback(callbackNode, ccb[documentControllerName][callbackName], documentCallbackControlEvents[i])
                else
                    print("Warning: Cannot found lua function [" .. documentControllerName .. ":" .. callbackName .. "] for docRoot selector")
                end
            end
        end

        --Variables
        local documentOutletNames = animationManager:getDocumentOutletNames()
        local documentOutletNodes = animationManager:getDocumentOutletNodes()

        for i = 1, table.getn(documentOutletNames) do
            local outletName = documentOutletNames[i]
            local outletNode = tolua.cast(documentOutletNodes[i],"cc.Node")
            
            if nil ~= ccb[documentControllerName] then
                ccb[documentControllerName][outletName] = tolua.cast(outletNode, proxy:getNodeTypeName(outletNode))
            end
        end
        --[[
        if (typeof(controller.onDidLoadFromCCB) == "function")
            controller.onDidLoadFromCCB();
        ]]--
        --Setup timeline callbacks
        local keyframeCallbacks = animationManager:getKeyframeCallbacks()

        for i = 1 , table.getn(keyframeCallbacks) do
            local callbackCombine = keyframeCallbacks[i]
            local beignIndex,endIndex = string.find(callbackCombine,":")
            local callbackType    = tonumber(string.sub(callbackCombine,1,beignIndex - 1))
            local callbackName    = string.sub(callbackCombine,endIndex + 1, -1)
            --Document callback

            if 1 == callbackType and nil ~= ccb[documentControllerName] then
                local callfunc = cc.CallFunc:create(ccb[documentControllerName][callbackName])
                animationManager:setCallFuncForLuaCallbackNamed(callfunc, callbackCombine);
            elseif 2 == callbackType and nil ~= owner2 then --Owner callback
                if "function" == type(owner2[callbackName]) then
                    local function callBack()
                        owner2[callbackName](owner2)
                    end
                    local callfunc = cc.CallFunc:create(callBack)
                    animationManager:setCallFuncForLuaCallbackNamed(callfunc, callbackCombine)
                else
                    print("Error! owner2's ", callbackName, " is not a function!")
                end
            end
        end
        --start animation
        local autoPlaySeqId = animationManager:getAutoPlaySequenceId()
        if -1 ~= autoPlaySeqId then
            animationManager:runAnimationsForSequenceIdTweenDuration(autoPlaySeqId, 0)
        end
    end

    return node
end

function CCBReaderLoad(strFilePath,proxy,owner, vecTable, conSize)
    return CCBReaderLoad2(strFilePath,proxy,owner, owner, vecTable, conSize)
end

local function CCBuilderReaderLoad(strFilePath,proxy,owner)
    --print("\n********** \n".."CCBuilderReaderLoad(strFilePath,proxy,owner)".." was deprecated please use ".. "CCBReaderLoad(strFilePath,proxy,owner)" .. " instead.\n**********")
    return CCBReaderLoad(strFilePath,proxy,owner)
end
rawset(_G,"CCBuilderReaderLoad",CCBuilderReaderLoad)

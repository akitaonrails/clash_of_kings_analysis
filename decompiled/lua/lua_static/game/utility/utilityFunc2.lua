function CheckItemDescNodeTouchBegan(touchNode, x, y)
    if touchInside(touchNode, x, y) then
        touchNode.x = x
        touchNode.y = y
        return true
    end
    return false
end

function CheckItemDescNodeTouchShow(touchNode, name, content, setColor)
    local x = touchNode.x
    local y = touchNode.y
    local pos = touchNode:convertToNodeSpace(cc.p(x, y))
    local curView = PopupViewController:call("getCurrentPopupView")
    if curView then
        local newPos = curView:convertToNodeSpace(cc.p(x, y))
        local descNode = CommonItemDescNode:call("create", name, content, false)
        curView:addChild(descNode)
        local size = descNode:getContentSize()
        local winSize = curView:getContentSize()
        if newPos.x < size.width *0.5+10 then
            newPos.x = size.width *0.5+10
        elseif newPos.x > winSize.width - size.width *0.5-10 then
            newPos.x = winSize.width - size.width *0.5-10
        end
        if setColor then
            descNode:call("setContentColor", setColor)
        end
        newPos.y = newPos.y + size.height * 0.5
        descNode:setPosition(newPos)
        touchNode.descNode = descNode
        return true
    end
end

function CheckItemDescNodeTouchMoved(touchNode, x, y)
    if touchNode.descNode and cc.pGetDistance(cc.p(touchNode.x, touchNode.y), cc.p(x,y)) > 20 then
        touchNode.descNode:removeFromParent()
        touchNode.descNode=nil
    end
end

function CheckItemDescNodeTouchEnded(touchNode, x, y)
    if touchNode.descNode then
        touchNode.descNode:removeFromParent()
        touchNode.descNode=nil 
        return true
    end
end

function getTimeoutForKey(strKey, seconds)
    local timeout = false
    seconds = seconds or 24*60*60 --1 day
    local worldTime = getWorldTime()
    local lastLogTime = cc.UserDefault:getInstance():getIntegerForKey(strKey, 0)
    if lastLogTime == 0 or (lastLogTime > 0 and (worldTime > (lastLogTime + seconds))) then 
        timeout = true
    end
    return timeout
end

function setTimeoutForKey(strKey, bTimeout)
    local tim = bTimeout and 0 or getWorldTime()
    cc.UserDefault:getInstance():setIntegerForKey(strKey, tim)
end

function createUpDownAniIcon(parentNode,iconName,posx,posy)
    posx = posx or 0
    posy = posy or 0
    local newIcon = CCLoadSprite:createSprite(iconName)
    newIcon:setAnchorPoint(cc.p(0.5, 0))
    newIcon:setPosition(posx, posy)
    local moveBy = cc.MoveBy:create(0.5, ccp(0, 5))
    local moveRBy = cc.MoveBy:create(0.5, ccp(0, -5))
    local fadeAction = cc.Sequence:create(moveBy, moveRBy)
    local fadeForever = cc.RepeatForever:create(fadeAction)
    newIcon:runAction(fadeForever)
    if parentNode then
        parentNode:addChild(newIcon)
    end
    return newIcon
end

function createGoodsNewIcon(parentNode,posx,posy,scale)
    if not parentNode then 
        return false
    end
    posx = posx or 0
    posy = posy or 0
    scale = scale or 1
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "GoodsIconNewNotice.ccbi"
    local node = CCBReaderLoad(ccbiUrl, proxy, parentNode)
    if nil == node then
        MyPrint("GoodsIconNewNotice node == nil !!!!!")
        return false
    end
    node:setPosition(posx, posy)
    parentNode:addChild(node)
    local langCode = CCCommonUtilsForLua:call("getLanguage")
    local iszhcn = langCode=="zh_CN" 
    parentNode.m_nodeZHCN:setVisible(iszhcn)
    parentNode.m_nodeZHCN:setScale(scale)
    parentNode.m_nodeOthers:setVisible(not iszhcn)
    parentNode.m_nodeOthers:setScale(scale)
    return true
end

function getToolCount( itemId )
    local count = 0 
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
    if tinfo then
        count = tinfo:call("getCNT")
    end
    return count
end

--包内particle目录下的粒子特效
function createParticles(params)
    if params.isCreateNewParNode then
        params.parNode = cc.Node:create()
    else
        if not params.parNode then
            return
        end
        if params.isClearBeforeAdd then
            params.parNode:removeAllChildren()
        end
    end
    
    for k, vp in pairs(params.tblParticles) do
        local particle = ParticleController:call("createParticle", vp)
        if particle then
            particle:setContentSize(cc.size(9999, 9999))
            params.parNode:addChild(particle)
            
            if params.tblPositions and params.tblPositions[k] then
                particle:setPosition(params.tblPositions[k])
            end
            
            if params.scale then
                particle:setScale( params.scale)
            end
        end
    end
    return params.parNode
end

--dresource/skinparticle目录下的粒子特效
-- params:parNode,tblParticles,tblPositions,isCreateNewParNode,isClearBeforeAdd
function createParticlesNode(params)
    if params.isCreateNewParNode then 
        params.parNode = cc.Node:create()
    else
        if not params.parNode then 
            dump("createParticlesNode+++ error, no parNode")
            return 
        end
        if params.isClearBeforeAdd then
            params.parNode:removeAllChildren()
        end
    end
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"
    for k,vp in pairs(params.tblParticles) do 
        local particle = ParticleController:call("createParticleForLua", rootPath..vp)
        if particle then 
            particle:setContentSize(cc.size(9999, 9999))
            params.parNode:addChild(particle)
            if params.tblPositions and params.tblPositions[k] then 
                particle:setPosition(params.tblPositions[k])
            end
             if  params.scale then
               particle:setScale( params.scale)
              end

        end
    end
    return params.parNode
end

function fadeOutAllNodes( rootNode,time )
    if rootNode then 
        local fadeout = cc.FadeOut:create(time)
        rootNode:setOpacity(255)
        rootNode:runAction(fadeout)
        local childTable = rootNode:getChildren()
        if #childTable > 0 then 
            for i = 1, #childTable do
                local child = childTable[i]
                if child then 
                    fadeOutAllNodes(child,time)
                end
            end
        end
    end
end

function fadeInAllNodes( rootNode,time )
    if rootNode then
        local fadein = cc.FadeIn:create(time)
        rootNode:setOpacity(0)
        rootNode:runAction(fadein)
        local childTable = rootNode:getChildren()
        if #childTable > 0 then 
            for i = 1, #childTable do
                local child = childTable[i]
                if child then 
                    fadeInAllNodes(child,time)
                end
            end
        end
    end
end

function getSafeSprite( spriteFrameName,defaultFrameName )
    local picFrame = CCLoadSprite:call("getSF", spriteFrameName)
    return picFrame and cc.Sprite:createWithSpriteFrame(picFrame) or CCLoadSprite:call("createSprite", defaultFrameName),not picFrame
end


function whyNodeUnVisible( node )
    assert(node:getParent())
    local opa = node:getOpacity()
    local visi = node:isVisible() and 1 or 0
    local scale = node:getScale()
    local px,py = node:getPosition()

    local pa = node:getParent()
    local wp = pa:convertToWorldSpace(cc.p(px,py))
end

function cclog( ... )
    if LUA_DEBUG == 1 then
        local file = debug.getinfo(2, 'S').source
        local line = debug.getinfo(2, 'l').currentline
        print(string.format("[cclog %s:%s] %s",file,line,string.format_custom(...)))
    end
end

--国家地区判断
function checkIsFromCountry(country,useLanguage)
    --默认加入语言判断
    if useLanguage == nil then
        useLanguage = true
    end
    --国家
    local _fromCountry = GlobalData:call("shared"):getProperty("fromCountry")    
    --平台
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _analyticID = GlobalData:call("shared"):getProperty("analyticID")
    --注册国家
    local _regCountry = playerInfo:call("getRegCountry")
    --语言
    local _langCode = CCCommonUtilsForLua:call("getLanguage")    
    
    --判断函数
    local function matchCountry(fromCountry,regCountry,analyticID,langCode)
        if useLanguage and _langCode == langCode then
            return true
        end
        if fromCountry == _fromCountry or _regCountry == regCountry or _analyticID == analyticID then
            return true
        end
        return false
    end

    local switch = {
        --伊朗
        IR = matchCountry("IR","IR","cafebazaar","ar"),

        --TODO
        --继续添加国家判断
    }

    if nil ~= switch[country] then
        return switch[country]
    end
    return false
end

--设置怀旧服服务器id偏移
function resetGreenServerId(currentServerId,forceChange)
    local serverId = atoi(currentServerId)
    if serverId > GREEN_SERVER_ID_OFFSET and (GlobalDataCtr.checkIsGreenServer() or forceChange) then
        serverId = serverId - GREEN_SERVER_ID_OFFSET                                   
    end 
    return serverId 
end

--格式化离线时长，根据有效数控制精准度
--@param: offLineTime-毫秒级时时间戳; number-有效数个数，默认是1个有效数
function formatOffLineTime( offLineTime, validNumber)
    -- 42600075=年
    -- 42600076=月
    -- 105590=分钟
    -- 105591=小时
    -- 105592=天
    -- 105593=之前
    if nil == validNumber then
        validNumber = 1
    end
    validNumber = math.min(validNumber,5)
    local dt = getTimeStamp() - math.ceil(offLineTime/1000)
    local YEAR = 365*24*60*60
    local MONTH = 30*24*60*60
    local DAY = 24*60*60
    local HOUR = 60*60
    local MINUTE = 60
    local timeStr = ""

    --递归时间
    local function getTimeStr( _time, validNumber)
        if validNumber <= 0 then
            return
        end
        if _time >= YEAR then
            local year = math.floor(_time / YEAR)
            timeStr = timeStr..year..getLang("42600075")
            validNumber = validNumber - 1
            return getTimeStr(_time % YEAR, validNumber)
        elseif _time >= MONTH then
            local month = math.floor(_time / MONTH)
            timeStr = timeStr..month..getLang("42600076")
            validNumber = validNumber - 1
            return getTimeStr(_time % MONTH, validNumber)
        elseif _time >= DAY then
            local day = math.floor(_time / DAY)
            timeStr = timeStr..day..getLang("105592")
            validNumber = validNumber - 1
            return getTimeStr(_time % DAY, validNumber)
        elseif _time >= HOUR then
            local hour = math.floor(_time / HOUR)
            timeStr = timeStr..hour..getLang("105591")
            validNumber = validNumber - 1
            return getTimeStr(_time % HOUR, validNumber)
        elseif _time > MINUTE then
            local min = math.floor(_time / MINUTE)
            timeStr = timeStr..min..getLang("105590")
            validNumber = validNumber - 999
            return getTimeStr(_time % MINUTE, validNumber)
        else
            validNumber = validNumber - 1
            timeStr = "1"..getLang("105590")
            return      
        end 
    end

    getTimeStr(dt,validNumber)
    return timeStr
end
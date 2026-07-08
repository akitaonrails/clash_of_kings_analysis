require("game.utility.utilityFunc2")
CCCommonUtilsForLua = CCCommonUtilsForLua or {}

local tostring = tostring
local string = string
local CCSafeNotificationCenter = CCSafeNotificationCenter
local math = math
local CustomUtility = require("Editor.CustomUtility")
local JumpHandler = require("game.utility.JumpHandler")

-- 通用触摸范围
function isTouchInside(node, x, y) --保持api名一致的版本
    return touchInside(node, x, y)
end

function touchInside(touchnode, x, y)
    if touchnode == nil or touchnode:getParent() == nil then
        return false
    end

    -- if touchnode:isVisible(true) == false then return false end

    local pos = touchnode:getParent():convertToNodeSpace(cc.p(x,y))
    local rect = touchnode:getBoundingBox()
    if cc.rectContainsPoint(rect,pos) == true then
        return true
    end

    return false
end

function isTouchInsideVis(touchnode, x, y)
    if touchnode == nil or touchnode:getParent() == nil then
        return false
    end

    if touchnode:isVisible(true) == false then return false end

    local pos = touchnode:getParent():convertToNodeSpace(cc.p(x,y))
    local rect = touchnode:getBoundingBox()
    if cc.rectContainsPoint(rect,pos) == true then
        return true
    end

    return false
end

--是否点击在菱形内https://blog.csdn.net/richard9006/article/details/80916339
function isTouchInRhombus(touchnode, x, y)
    if not touchnode then return false end
    if not touchnode:getParent() then return false end

    local pos = touchnode:getParent():convertToNodeSpace(ccp(x, y))
    local rect = touchnode:getBoundingBox()

    local Tw = rect.width
    local Th = rect.height

    local Ax = math.abs(pos.x - rect.x - Tw / 2)
    local Ay = math.abs(pos.y - rect.y - Th / 2)

    return Ax * Th + Ay * Tw < Tw * Th * 0.5
end

--MM: 触碰began和end的距离是否可以激活touch，即差值<=指定值，经常用到的函数╮(╯_╰)╭
--ret:true/false，是否触发点击事件。
--x,y:end点的x和y坐标。
--tabOrY:began点的坐标，如果传入ccpoint，就两者都判断，如果传入int，则当成y来判断。
--dist:差值阈值，如果不写，默认18。
function isTouchTriggered(x, y, tabOrY, dist)
    if dist == nil then
        dist = 18
    end
    local ret = false --默认返回值
    local tp = type(tabOrY)
    if tp == "table" then
        if math.abs(x - tabOrY.x) <= dist and math.abs(y - tabOrY.y) <= dist then
            return true
        end
    elseif tp == "number" then
        if math.abs(y - tabOrY) <= dist then
            return true
        end
    end
    return ret
end


--两点距离
function ccpDistance(p1, p2)
    assert(p1 and p2, "p1 or p2 can't be nil")
    
    return math.sqrt(math.pow(tonumber(p1.x) - tonumber(p2.x), 2) + math.pow(tonumber(p1.y) - tonumber(p2.y), 2))
end

-- 计算俩点间距离平方，减少计算
function ccpSquareDistance(p1, p2)
    assert(p1 and p2, "p1 or p2 can't be nil")
    
    return math.pow(atoi(p1.x) - atoi(p2.x), 2) + math.pow(atoi(p1.y) - atoi(p2.y), 2)
end

SEC_OF_MIN  = 60
SEC_OF_HOUR = 3600
SEC_OF_DAY = 86400

-- 格式化时间
function format_time(t)
    local hour = math.floor(t / SEC_OF_HOUR)
    local min  = math.floor ((t % SEC_OF_HOUR) / SEC_OF_MIN)
    local sec  = t - hour * SEC_OF_HOUR - min * SEC_OF_MIN
    if hour >= 24 then
        local day = math.floor(hour / 24)
        hour = hour - day * 24
        return string.format("%dd %02d:%02d:%02d", day, hour, min, sec)
    elseif hour > 0 then
        return string.format("%02d:%02d:%02d", hour, min, sec)
    else 
        return string.format("%02d:%02d", min, sec)
    end
end

-- 队列格式化时间
function format_time_q(t)
    local hour = math.floor(t / SEC_OF_HOUR)
    local min  = math.floor ((t % SEC_OF_HOUR) / SEC_OF_MIN)
    local sec  = t - hour * SEC_OF_HOUR - min * SEC_OF_MIN
    if hour >= 24 then
        local day = math.floor(hour / 24)
        hour = hour - day * 24
        return string.format("%dd %02d:%02d:%02d", day, hour, min, sec)   
    else 
        return string.format("%02d:%02d:%02d", hour, min, sec)
    end
end


function format_Daytime(t)
    return format_time(t)
end

function getDateTime(t, format) 
    return os.date(format,t/1000)
end

--c系同名快捷宏
function CC_SECTOA(t)
    return format_time(t)
end

--c系同名快捷宏
function CC_ITOA(num)
    return tostring(num)
end

--c系同名快捷宏
function CC_ITOA_1(float)
    return string.format("%.1f", float)
end

--c系同名函数
function atoi(str)
    return tonumber(str) or 0
end

-- 数字转成 ***,***格式字符串
function CC_CMDITOA(num)
    -- body
    local ov = tonumber(num)
    ov = math.floor(ov) --MM: float不展示小数点后
    local txt = tostring(ov >= 0 and ov or -ov)
    local length = #txt
    local newNum = nil
    local index = 0
    for i = 1, length, 3 do
        local newStr = string.sub(txt, -i-2, -i)
        -- dump(" newStr is: "..newStr) --除错自行打开
        if not newNum then
            newNum = newStr
        else
            newNum = newStr..","..newNum
        end
    end
    return ov >= 0 and newNum or "-" .. newNum
end

--c系同名快捷宏
function CC_CMDITOAL(long)
    return CC_CMDITOA(long)
end

local quantity = {" ", "K", "M", "G", "T", "P", "E"}
function CC_ITOA_K(num)
    if (num >= 1000) then
        local i = 1
        while (num / 1000 >= 1) do
            num = num / 1000
            i = i + 1
        end
        return string.format("%.1f", num - 0.0499999) .. quantity[i]
    else
        return tostring(num)
    end
end

-- 与 CC_ITOA_K 相同的单位缩写逻辑，但不保留小数位
function CC_ITOA_K_INT(num)
    if (num >= 1000) then
        local i = 1
        while (num / 1000 >= 1) do
            num = num / 1000
            i = i + 1
        end
        return tostring(math.floor(num)) .. quantity[i]
    else
        return tostring(num)
    end
end

function CC_ITOA_2K(num)
    if (num >= 1000) then
        local i = 1
        while (num / 1000 >= 1) do
            num = num / 1000
            i = i + 1
        end
        local pfNum = "%.1f"
        if math.floor(num * 10) ~= num * 10 then
            pfNum = "%.2f"
        end
        return string.format(pfNum, num - 0.00499999) .. quantity[i]
    else
        return tostring(num)
    end
end

function table_is_empty(t)
    return _G.next( t ) == nil
end

-- 取当前世界时间
function getWorldTime()
    -- return tonumber(LuaController:comFunc("getWorldTime", 0):getValue())
    return GlobalDataCtr.getWorldTime()
end

function getTimeStamp()
    -- return GlobalData:call("shared"):call("getTimeStamp")
    return GlobalDataCtr.getTimeStamp()
end

-- 返回精确到毫秒的时间戳,单位为秒,包含小数部分
-- 如1757319956.7622
function getTimeStampWithMicroSeconds()
    return GlobalDataCtr.getTimeStampWithMicroSeconds()
end

-- 表交换
function swapTableKey(tbl, key1, key2)
    local tmp = tbl[key1]
    tbl[key1] = tbl[key2]
    tbl[key2] = tmp
end

-- 根据高度自动添加图片
function addWrapSprite(node, spriteName, height)
    local length = 0
    local sprieHeight
    while (length < height) do
        local spr = CCLoadSprite:createSprite(spriteName)
        sprieHeight = sprieHeight or spr:getContentSize().height
        spr:setAnchorPoint(cc.p(0.5, 1))
        node:addChild(spr)
        spr:setPositionY(0- length)
        length = length + sprieHeight
    end
end

-- 创建动态下载资源
function createDynamicResSpr(zipName, plistName, picName, defaultPlistName, defaultImageName)
    local tableDrrParam = {name = zipName}
    local tableSpriteParam={}
    tableSpriteParam.resDefaultType =2
    tableSpriteParam.plistName=cc.FileUtils:getInstance():getWritablePath() .."dresource/"..plistName
    tableSpriteParam.imageName=picName
    tableSpriteParam.defaultPlistName=defaultPlistName or ""
    tableSpriteParam.defaultImageName=defaultImageName or ""
    local spr =IFDDNodeBase:call("createDDNode","IFDDSprite",tableSpriteParam,tableDrrParam)
    return spr
end


-- table转dict，
--MM: 请使用这个lua起手的版本，cocos自带的版本嵌套二层dict会报错。
function luaToDict(tbl, numToString)
    if table_is_empty(tbl or {}) then
        return
    end

    local _dict = CCDictionary:create()
    for key, value in pairs(tbl) do
        local typeStr = type(value)
        if typeStr == "string" then
            _dict:setObject(CCString:create(value), tostring(key))
        elseif typeStr == "number" then
            if numToString then
                _dict:setObject(CCString:create(tostring(value)), tostring(key))
            else
                _dict:setObject(CCDouble:create(value), tostring(key))
            end
            
        elseif typeStr == "boolean" then
            _dict:setObject(CCBool:create(value), tostring(key))
        elseif typeStr == "table" then
            local data
            if #value > 0 then
                data = luaToArray(value, numToString)
            else
                data = luaToDict(value, numToString)
            end
            if data then
                _dict:setObject(data, tostring(key))
            end
        else
            dump(" their is something wrong ["..tostring(value).."]")
        end
    end

    return _dict
end

-- 向后台发协议某个字段是dictionary可以用这个 字典里面数字不能超过int32_max
function luaToDict4Cmd(tbl)
    if table_is_empty(tbl or {}) then
        return
    end

    local _dict = CCDictionary:create()
    for key, value in pairs(tbl) do
        local typeStr = type(value)
        if typeStr == "string" then
            _dict:setObject(CCString:create(value), tostring(key))
        elseif typeStr == "number" then
            _dict:setObject(CCInteger:create(value), tostring(key))
        elseif typeStr == "boolean" then
            _dict:setObject(CCBool:create(value), tostring(key))
        elseif typeStr == "table" then
            local data
            if #value > 0 then
                data = luaToArray(value)
            else
                data = luaToDict(value)
            end
            if data then
                _dict:setObject(data, tostring(key))
            end
        else
            dump(" their is something wrong ["..tostring(value).."]")
        end
    end

    return _dict
end

--[[
    luaToDictAutoConvert
    * number 类型存入 CCDictionary 时，
        （1）numToString 为 nil 或 false，会根据数值是否为整数，转换成 CCInteger 或 CCFloat
        （2）numToString 为 true，以 CCString 格式存储
    * 其他Lua类型不会发生转换

    ！！！ 协议中慎用 luaToArray、luaToDict、luaToDict4Cmd。这三个方法都存在多层级Table转换时，整数类型丢失，导致后端收不到数据的问题

    空table中加入forceToArray字段( {forceToArray = true} )，使空table强制视为array，（forceToArray不会写入到协议数据中）
]]
function luaToDictAutoConvert(tbl, numToString)
    if table_is_empty(tbl or {}) then
        return
    end

    local _dict = CCDictionary:create()
    for key, value in pairs(tbl) do
        if key ~= "forceToArray" then
            local typeStr = type(value)
            if typeStr == "string" then
                _dict:setObject(CCString:create(value), tostring(key))
            elseif typeStr == "number" then
                if numToString then
                    _dict:addObject(CCString:create(tostring(value)))
                else
                    local tmp = math.floor(value)
                    if value == tmp then
                        _dict:setObject(CCInteger:create(value), tostring(key))
                    else
                        _dict:setObject(CCFloat:create(value), tostring(key))
                    end
                end
            elseif typeStr == "boolean" then
                _dict:setObject(CCBool:create(value), tostring(key))
            elseif typeStr == "table" then
                local data
                if #value > 0 or value.forceToArray then
                    data = luaToArrayAutoConvert(value, numToString)
                else
                    data = luaToDictAutoConvert(value, numToString)
                end
                if data then
                    _dict:setObject(data, tostring(key))
                end
            else
                dump(" their is something wrong ["..tostring(value).."]")
            end
        end
    end

    return _dict
end

--[[
    luaToArrayAutoConvert
    * number 类型存入 CCArray 时，
        （1）numToString 为 nil 或 false，会根据数值是否为整数，转换成 CCInteger 或 CCFloat
        （2）numToString 为 true，以 CCString 格式存储
    * 其他Lua类型不会发生转换

    ！！！ 协议中慎用 luaToArray、luaToDict、luaToDict4Cmd。这三个方法都存在多层级Table转换时，整数类型丢失，导致后端收不到数据的问题

    空table中加入forceToArray字段( {forceToArray = true} )，使空table强制视为array，（forceToArray不会写入到协议数据中）
]]
function luaToArrayAutoConvert(tbl, numToString)
    if table_is_empty(tbl or {}) then
        return
    end

    if #tbl == 0 then
        if tbl.forceToArray then
            return CCArray:create()
        end
        return 
    end

    local _arry = CCArray:create()
    for i = 1, #tbl do
        local value = tbl[i]
        local typeStr = type(value)
        -- dump(" typeStr is: "..typeStr)
        if typeStr == "string" then
            _arry:addObject(CCString:create(value))
        elseif typeStr == "number" then
            if numToString then
                _arry:addObject(CCString:create(tostring(value)))
            else
                local tmp = math.floor(value)
                if value == tmp then
                    _arry:addObject(CCInteger:create(value))
                else
                    _arry:addObject(CCFloat:create(value))
                end
            end
        elseif typeStr == "boolean" then
            _arry:addObject(CCBool:create(value))
        elseif typeStr == "table" then
            local data
            if #value > 0 then
                data = luaToArrayAutoConvert(value, numToString)
            else
                data = luaToDictAutoConvert(value, numToString)
            end
            if data then
                _arry:addObject(data)
            end
        else
            dump(" their is something wrong ["..tostring(value).."]")
        end
    end

    return _arry
end

function luaToArray(tbl, numToString)
    if table_is_empty(tbl or {}) then
        return
    end

    if #tbl == 0 then
        return 
    end

    local _arry = CCArray:create()
    for i = 1, #tbl do
        local value = tbl[i]
        local typeStr = type(value)
        -- dump(" typeStr is: "..typeStr)
        if typeStr == "string" then
            _arry:addObject(CCString:create(value))
        elseif typeStr == "number" then
            if numToString then
                _arry:addObject(CCString:create(tostring(value)))
            else
                local tmp = math.floor(value)
                if value == tmp then
                    _arry:addObject(CCInteger:create(value))
                else
                    _arry:addObject(CCFloat:create(value))
                end
            end
        elseif typeStr == "boolean" then
            _arry:addObject(CCBool:create(value))
        elseif typeStr == "table" then
            local data
            if #value > 0 then
                data = luaToArray(value, numToString)
            else
                data = luaToDict(value, numToString)
            end
            if data then
                _arry:addObject(data)
            end
        else
            dump(" their is something wrong ["..tostring(value).."]")
        end
    end

    return _arry
end
-- 创建奖励飞翔状态
function createTableFlyReward(tbl, showBg)
    if table_is_empty(tbl or {}) then
        return
    end
    -- dump(tbl, " createTableFlyReward ~~~~ tbl is; ")
    if showBg == nil then
        showBg = true
    end
    local rwdArr = luaToArray(tbl)    
    PortActController:call("flyReward", rwdArr, showBg)
    local rwdInfo = RewardController:call("retReward", rwdArr)
    CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
end

--CCLabelIF setMaxScaleXByWidth
function setMaxScaleXByWidth(label, width)
    local fw = label:getContentSize().width
    if (fw > width) then
        local sx = label:getScaleX()
        local sy = label:getScaleY()
        local ts = width / fw 
        if (sx >= 0 ) then
            if (ts > math.abs(sy)) then
                label:setScaleX(math.abs(sy))
            else
                label:setScaleX(ts)
            end
        else
            if (ts > math.abs(sy)) then
                label:setScaleX(- math.abs(sy))
            else
                label:setScaleX(-ts)
            end
        end
    end
end

--IFCommonUtils shouldForceChangePic
function shouldForceChangePic(picStr)
    local newIcon_country = GlobalData:call("shared"):getProperty("newIcon_country")
    local language = CCCommonUtilsForLua:call("getLanguage")
    local b, e = string.find(newIcon_country, language)
    if b == nil then
        if (CCCommonUtilsForLua:call("isNewIcon", picStr)) then
            return true
        end
    end

    return false
end

function addTestLayerColor(node, color)
    if not color then
     color = 127
    end
    local size = node:getContentSize()
    local layer = cc.LayerColor:create(cc.c4b(color, color, color, 127), size.width, size.height)
    node:addChild(layer, -1)
end

--倒序table（此函数仅能够使key为1-n的数组形式table生效)
function tableReverse(table)
    local retTab = {}
    for index = 1, #table do
        retTab[#table - index + 1] = table[index]
    end
    return retTab
end

-- 有序遍历稀散表迭代器
-- example
-- t = {nil, nil, 30, nil, 20, nil, 10}
-- for index, value in ipairs4ScatteredT(t) do
--     print(index, value)
-- end
-- output: 3   30
--         5   20
--         7   10
function ipairs4ScatteredT(t, compare)
    local keys = {}
    local values = {}
    
    for k, v in pairs(t) do
        keys[#keys + 1] = k
    end

    if compare then
        table.sort(keys, compare)
    else
        table.sort(keys, function(a, b)  
                            return atoi(a) < atoi(b)  
                        end) 
    end

    local index = 0
    return function()
        index = index + 1
        return keys[index], t[keys[index]]
    end
end


--获取任意表长度
function sizen(t)
    local count = 0
    for _, _ in pairs(t) do
        count = count + 1
    end

    return count
end
--创建标签：添加原价划线、现价
function setLabelReduce(lbl, showType, value, isEnough, isNew)
  local luckyDayNodeTag = 85713;
    local luckyDayNode = lbl:getParent():getChildByTag(luckyDayNodeTag)
    if showType == 0 then
        -- 隐藏luckyDayNode
        if luckyDayNode ~= nil then
            luckyDayNode:removeFromParent()
        end
        return;
    end
    
    if luckyDayNode == nil then

        luckyDayNode = cc.Node:create()
        lbl:getParent():addChild(luckyDayNode);
        luckyDayNode:setPosition(lbl:getPosition())
        luckyDayNode:setTag(luckyDayNodeTag);
        
        local line = CCLoadSprite:call("createSprite","Recharge_cha1.png")
        line:setAnchorPoint(ccp(0.5, 0.5))
        luckyDayNode:addChild(line);
        line:setTag(1);
        
        local fontsize = lbl:getSystemFontSize()
        local reducedLbl = cc.Label:create()
        luckyDayNode:addChild(reducedLbl);
        reducedLbl:setTag(2);
        reducedLbl:setSystemFontSize(fontsize+1);
        reducedLbl:setAnchorPoint(ccp(0, 0.5))
        reducedLbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
      reducedLbl:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    end
    
    local line = luckyDayNode:getChildByTag(1)

    local lbWidth = lbl:getContentSize().width
    local lbHeight = lbl:getContentSize().height
    local lbX, lbY = lbl:getPosition()

    local posX = 0 - lbWidth * lbl:getAnchorPoint().x
    local posY = 0 - lbHeight * lbl:getAnchorPoint().y
    
    line:setPosition(ccp(posX + lbWidth*0.5, 0));
    line:setScaleX((lbWidth+6)/line:getContentSize().width);
    line:setOpacity(200);
    
    local reducedLbl = luckyDayNode:getChildByTag(2)
    reducedLbl:setString(value)
    if isEnough then
      if isNew == true then
            reducedLbl:setColor(cc.c3b(124, 187, 148))
        else
            reducedLbl:setColor(cc.c3b(0, 255, 0))
        end
    else
      reducedLbl:setColor(cc.c3b(255, 0, 0))
    end
    
    if showType == 1 then    --右侧显示
        reducedLbl:setPosition(ccp(posX + lbWidth + 10, 0))
    else                --下方显示
        local rdHeight = reducedLbl:getContentSize().height
        reducedLbl:setPosition(ccp(posX, posY - rdHeight*0.5));
    end
end

--params: lbl, showType, value, isEnough, isNew, txtClr, fontSize
function setLabelReduceX( params )
    setLabelReduce(params.lbl, params.showType, params.value, params.isEnough, params.isNew)
    local labelx = params.lbl:getParent():getChildByTag(85713)
    if labelx then 
        labelx = labelx:getChildByTag(2)
        if labelx then 
            if params.txtClr then 
                labelx:setColor(params.txtClr)
            end
            if params.fontSize then
                labelx:setSystemFontSize(params.fontSize)
            end

            if params.anchor then
                labelx:setAnchorPoint(params.anchor)
            end

            if params.posX then
                labelx:setPositionX(params.posX)
            end

            if params.posY then
                labelx:setPositionY(params.posY)
            end
        end
    end
end

--按分隔符分割字符串
-- string.split某些情况和CCCommonUtils::splitString结果不一样,故自己写一个
-- 当string.split("201070;", ";")时,会返回包含两个string的table,第二个string为空
function splitString(src, deli)
    src = tostring(src)
    deli = tostring(deli)
    local len = string.len(src)
    if (deli=="") then return src end
    local pos,arr = 0, {}
    for st,sp in function() return string.find(src, deli, pos, true) end do
        table.insert(arr, string.sub(src, pos, st - 1))
        pos = sp + 1
    end
    if pos <= len then table.insert(arr, string.sub(src, pos)) end
    return arr
end

-- 自动延时函数
function runTimeDelayFunc(node, func, delayTime)
    delayTime = delayTime or 1
    local fun = cc.CallFunc:create(func)
    local sc = cc.Sequence:create(cc.DelayTime:create(delayTime), fun)
    node:runAction(sc)
end

-- 简化注册函数逻辑， 传入self.func，若是使用本地参数，则外外面再套一层 function(_, ref) 内部使用参数 end
function registerScriptObserver(self, func, key)
    local function callBack(ref)
        -- 添加保护，不是有效的C类型且不为 table的 不做处理。
        if tolua.isnull(self) and tolua.type(self) ~= "table" then
        else
            func(self, ref)
        end
    end
    -- local t = tolua.cast(self, "cc.Node")
    -- local handler = t:registerHandler(callBack)
    local handler = luaRegisterHandler(callBack)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler, key)
end

function unregisterScriptObserver(self, key)
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, key)
end

function postNotification(regKey, objParam)
    CCSafeNotificationCenter:call("postNotification", regKey, objParam)
end

-- 英雄试炼是否开启
function CCCommonUtilsForLua.isHeroChallengeOpen(  )
    MyPrint("CCCommonUtilsForLua.isHeroChallengeOpen")
    -- 分城是否开启
    if ImperialSceneLuaManager.getInstance():isLeftSceneOpened() == false then
        MyPrint("isLeftSceneOpened == false")
        return false
    end

    -- 英雄建筑是否开启
    if CCCommonUtilsForLua:call("isFunOpenByKey", "general") ==  false then
        MyPrint("hero open == false")
        return false
    end
    local funinfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_HALLOFHERO_ID)
    if nil == funinfo then
        MyPrint("no hero build")
        return false
    end
    if funinfo:call("isUnLock") == false then
        MyPrint("hero build lock")
        return false
    end

    -- 英雄试炼是否开启
    if CCCommonUtilsForLua:call("isFunOpenByKey", "hero_challenge") == false then
        MyPrint("hero challenge open == false")
        return false
    end

    MyPrint("isHeroChallengeOpen == true")
    return true
end

-- 跳转
function CCCommonUtilsForLua.jumpToTarget( goType, goItemId )
    local tempGoType = math.tonumber(goType)
    MyPrint("goType ",goType," goItemId ",goItemId)
    local currentSceneId = SceneController:call("getCurrentSceneId")
    --获取UI上一个Node执行延迟方法
    local delayNode = UIComponent:call("getNodeByIndex","UI_world_go")
    --移动到指定建筑物
    local function moveToBuildByTypeAndId(isSpe,itemId)
        local scene = ImperialScene:call("getInstance")
        local bid = tonumber(itemId)
        if nil ~= scene then
            if isSpe then
                scene:call("onMoveToSpeBuildAndPlay", bid)                
            else
                bid = FunBuildController:call("getMaxLvBuildByType", bid)
                if bid > 0 then
                    scene:call("onMoveToBuildAndPlay", bid)
                else
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("133250"))
                end
            end
        end
    end

    local hd = nil
    repeat
        if not JumpHandler[tempGoType] then
            break
        end

        -- 1.type 直接可调用
        if type(JumpHandler[tempGoType]) == "function" then
            hd = JumpHandler[tempGoType]
            break
        end

        -- 2.第二层 goItemId
        if JumpHandler[tempGoType][goItemId] and type(JumpHandler[tempGoType][goItemId]) == "function" then
            hd = JumpHandler[tempGoType][goItemId]
            break
        end

        -- 3.goItemId转string再试一下 C++很多传的int
        if JumpHandler[tempGoType][tostring(goItemId)] and type(JumpHandler[tempGoType][tostring(goItemId)]) == "function" then
            hd = JumpHandler[tempGoType][tostring(goItemId)]
            break
        end
    until true
    if hd then
        hd(goType, goItemId,currentSceneId,delayNode,moveToBuildByTypeAndId)
    end
end

function CCCommonUtilsForLua.jumpBuild(buildInfo)
    -- 跳转至建筑 包括主城、永夜城
    local sceneType = buildInfo:getProperty('m_scene')
    if sceneType == BuildSceneType.NightCity then
        local buildingKey = buildInfo:getProperty('itemId')
        CCCommonUtilsForLua.jumpToTarget('13', buildingKey)
    else
        local buildingType = buildInfo:getProperty('type')
        CCCommonUtilsForLua.jumpToTarget('1', buildingType)
    end
    PopupViewController:call("removeAllPopupView")
end

--快速增加OnEnter/OnExit/OnCleanup的NodeEvent注册。
function registerNodeEventHandler(node_in)
    local node = node_in
    if not node then
        return
    end

    local function onNodeEvent(event)
        if event == "enter" then
            if node.onEnter then
                node:onEnter()
            end
        elseif event == "exit" then
            if node.onExit then
                node:onExit()
            end
        elseif event == "cleanup" then
            if node.onCleanup then
                node:onCleanup()
            end
        end
    end

    node:registerScriptHandler(onNodeEvent)
end

-- OnEnter/OnExit/OnCleanup的EventHandler注册到owner的ccb子节点中
-- 针对没有加ui类支持的老页面，PopupInView非栈顶页面的cleanup事件不触发的优化修改
function registerNodeCcbEventHandler(owner, ccb)
    local node = ccb
    if not node then
        return
    end

    local function onNodeEvent(event)
        if event == "enter" then
            if owner.onEnter then
                owner:onEnter()
            end
        elseif event == "exit" then
            if owner.onExit then
                owner:onExit()
            end
        elseif event == "cleanup" then
            if owner.m_onCleanCalled__ then
                return
            end
            if owner.onCleanup then
                owner.onCleanup(owner)
                owner.m_onCleanCalled__ = true
            end
        end
    end

    node:registerScriptHandler(onNodeEvent)
end

--快速增加onTouchXXX系列注册。
function registerTouchHandler(node_in)
    local node = node_in
    if not node then
        return
    end

    local function onTouch(eventType, x, y)  
        if eventType == "began" then
            if node.onTouchBegan then
                return node.onTouchBegan(node, x, y)
            else
                return false
            end
        elseif eventType == "moved" then
            if node.onTouchMoved then
                return node.onTouchMoved(node, x, y)
            else
                return false
            end
        else
            if node.onTouchEnded then
                return node.onTouchEnded(node, x, y)
            else
                return false
            end
        end
    end

    node:registerScriptTouchHandler(onTouch)
    node:setTouchEnabled(true)
end

--MM 2016.12.13
--快速增加table view的注册函数，有待全面添加，目前为够用即可。
--目前有一个TableViewExt.lua，那个武装过火，遂采用了这个简单流派。
-- ret: void | param: ui(某个ui，传入self即可), tableView(即tableView本尊)
function registerTableViewHandler(ui, tableView)
    --NOTICE!!!! 还有ZOOM/HIGH_LIGHT/UNHIGH_LIGHT这3个事件，但是并没有用，看情况自行添加吧。

    --下面这个是旧时代的接口，实际已没有这个事件，留在这里告诫诸位。
    -- local function tableCellSizeForIndex(tab, idx)
    --     return ui:tableCellSizeForIndex(tab, idx)
    -- end

    local typeName = "function"

    if type(ui.scrollViewDidScroll) == typeName then
        local function scrollViewDidScroll(tab)
            return ui:scrollViewDidScroll(tab)
        end
        tableView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)
    end

    if type(ui.tableCellTouched) == typeName then
        local function tableCellTouched(tab, cell) 
            return ui:tableCellTouched(tab,cell)
        end
        tableView:registerScriptHandler(tableCellTouched,cc.TABLECELL_TOUCHED)
    end

    if type(ui.cellSizeForTable) == typeName then --十分重要！注意这个函数返回值不是cc.size(x,y)！而是两个连续数字x,y！！
        local function cellSizeForTable(tab, idx)
            return ui:cellSizeForTable(tab,idx)
        end
        tableView:registerScriptHandler(cellSizeForTable, cc.TABLECELL_SIZE_FOR_INDEX)
    end

    if type(ui.tableCellAtIndex) == typeName then
        local function tableCellAtIndex(tab, idx)
            return ui:tableCellAtIndex(tab, idx)
        end
        tableView:registerScriptHandler(tableCellAtIndex, cc.TABLECELL_SIZE_AT_INDEX)
    end

    if type(ui.numberOfCellsInTableView) == typeName then
        local function numberOfCellsInTableView(tab)
            return ui:numberOfCellsInTableView(tab)
        end
        tableView:registerScriptHandler(numberOfCellsInTableView, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    end

    if type(ui.tableCellWillRecycle) == typeName then
        local function tableCellWillRecycle(tab, cell)
            return ui:tableCellWillRecycle(tab, cell)
        end
        tableView:registerScriptHandler(tableCellWillRecycle, cc.TABLECELL_WILL_RECYCLE)
    end
end

local scheduler = cc.Director:getInstance():getScheduler()

--循环间隔调用某个func，综合支持有主体的self:func()与无主体的func()。
--ret:int，调用的entryId，请记录这个返回值，以用于unschedule。
--node:node，调用func函数的主体，即self，如果这个传nil，则直接调用func。
--func:function，要循环调用的函数。不能为空。
--time:float，调用间隔，默认1秒。
--isPaused:bool，是否暂停，一般默认用false，即直接启用。
function scheduleScriptFunc(node, func, time, isPaused)
    if isPaused == nil then
        isPaused = false
    end
    if time == nil then
        time = 1
    end

    if node == nil then
        return scheduler:scheduleScriptFunc(func, time, isPaused)
    else
        local laNode = node
        local function laFunc()
            func(laNode)
        end
        return scheduler:scheduleScriptFunc(laFunc, time, isPaused)
    end
end

--停止某个循环间隔调用。
--ret:void
--entryId:int 即scheduleScriptFunc返回的entryId。
function unscheduleScriptFunc(entryId)
    if entryId ~= 0 then
        scheduler:unscheduleScriptEntry(entryId)
    end
end

--帧频调用某个func，如果要停止的话，用楼下的unscheduleUpdate所有即可。
--@注意！@注意！@注意！调用这个可以不用先unschedule，因为函数里头已经提前帮你unschedule了！
--priority:int优先级，默认0。
function scheduleUpdate(node, func, priority)
    local what = tolua.cast(node, "cc.Node")
    if what ~= nil then
        if priority == nil then
            priority = 0
        end
        local function laFunc(dt)
            func(what, dt)
        end
        what:scheduleUpdateWithPriorityLua(laFunc, priority)
    end
end

--停止帧频调用。
--void|node
function unscheduleUpdate(node)
    local what = tolua.cast(node, "cc.Node")
    if what ~= nil then
        what:unscheduleUpdate()
    end
end

--适配Marquee的滚动方向。
function fitMarqueeStyle(marquee)
    CustomUtility:FitMarqueeStyle(marquee)
end

function checkAndRequireLuaFile(libname, path)
    if package.loaded[libname] ~= nil then
        return require(libname)
    else
        local path = path or cc.FileUtils:getInstance():getWritablePath().."lua"
        local path1 = ""
        local vvv = string.split(libname, ".")
        for i,v in ipairs(vvv) do
            if string.len(v) > 0 then
                path1 = path1 .. "/" .. v
            end
        end
        if path1 ~= "" then
            path1 = path .. path1 .. ".lua" 
            if cc.FileUtils:getInstance():isFileExist(path1) == true then
                dump("checkAndRequireLuaFile 44444444 ")
                return require(libname)
            end
        end
    end
    return nil
end

math = math or {}

-- 四舍五入
function math.round( f )
    return math.floor(f + 0.5)
end

-- 取整数部分
function math.int( f )
    if f >= 0 then
        return math.floor(f)
    else
        return math.ceil(f)
    end
end

-- 转成数
function math.tonumber( num )
    if nil == num then
        return 0
    end
    local tp = type(num)
    if tp == "string" then
        if num == "" then
            return 0
        else
            return tonumber(num) or 0
        end
    elseif tp == "number" then
        return tonumber(num)
    else
        return 0
    end
end


function checkTableViewOffsetRange(tableView)
    local curPos = tableView:getContentOffset()
    local minPos = tableView:minContainerOffset()
    local maxPos = tableView:maxContainerOffset()
    if curPos.x < minPos.x or curPos.y < minPos.y then
       tableView:setContentOffset(minPos)
    end
    if curPos.x > maxPos.x or curPos.y > maxPos.y then
       tableView:setContentOffset(maxPos)
    end
end

local dkjson = require("CommonLib.dkjson")

--adjust2.0统计函数。
--param和result为自己构建的(1)string(2)table，形如{ name="Luffy", age=15, equipId= {1,2,3,4} }，可随意嵌套。
--token:必传，必须是string
--param:可不传，传则必须是nil|string|table。
--result:可不传，传则必须是nil|string|table。
function sendAdjustStatistic(token, param, result)
    -- if type(token) ~= "string" then
    --     print("sendAdjustStatistic error! token is not a string")
    --     return
    -- end

    -- local paramType = type(param)
    -- if "nil" == paramType then
    --     param = ""
    -- elseif "string" == paramType then
    --     --
    -- elseif "table" == paramType then
    --     param = dkjson.encode(param)
    -- else
    --     print("sendAdjustStatistic error! param is invalid!")
    --     return
    -- end

    -- local resultType = type(result)
    -- if "nil" == resultType then
    --     result = ""
    -- elseif "string" == resultType then
    --     --
    -- elseif "table" == resultType then
    --     result = dkjson.encode(result)
    -- else
    --     print("sendAdjustStatistic error! result is invalid!")
    --     return
    -- end

    -- AppLibHelper:call("sendAdjustStatistic", token, param, result)
end

--adwords通用函数ConversionId版本。
--conversionId:string.
--label:string.
--value:string.
--isRepeatable:boolean, default(true).
--currencyCode:string, default("elex").
function reportWithConversionIdForAdwords(conversionId, label, value, isRepeatable, currencyCode)
    if "string" ~= type(conversionId) or "string" ~= type(label) or "string" ~= type(value) then
        print("reportWithConversionIdForAdwords error! conversionId/label/value one is not a string!")
        return
    end

    if nil == isRepeatable or "boolean" ~= type(isRepeatable) then
        isRepeatable = true
    end

    if nil == currencyCode or "string" ~= type(currencyCode) then
        currencyCode = "elex"
    end

    AppLibHelper:call("reportWithConversionIdForAdwords", conversionId, label, value, isRepeatable, currencyCode)
end


function DEBUG_TIME_BEGIN(key)
    if 1 == LUA_DEBUG then 
        LuaController:call("debugTimeBegin",key,"" )
    end
end

function DEBUG_TIME_END(  key)
    if 1 == LUA_DEBUG then 
        LuaController:call("debugTimeEnd",key,nil )
    end
end

function getItemBgByColor(color)
    color = atoi(color)

    if color == 0 then
        return "BG_zhuangbeikuang_bai.png";
    elseif color == 1 then
        return "BG_zhuangbeikuang_lv.png"
    elseif color == 2 then
        return "BG_zhuangbeikuang_lan.png"
    elseif color == 3 then
        return "BG_zhuangbeikuang_zi.png"
    elseif color == 4 then
        return "BG_zhuangbeikuang_cheng.png"
    elseif color == 5 then
        return "BG_zhuangbeikuang_jin.png"
    elseif color == 6 then 
        return "BG_zhuangbeikuang_hong.png"
    end

    return "BG_zhuangbeikuang_bai.png"
end

--1:白 2:绿 3:蓝 4:紫 5:橙 6:金
function getHexRgbaByQuality(quality)
    if quality == 1 then
        return "ffffffff"
    elseif quality == 2 then
        return "84e9aaff"
    elseif quality == 3 then
        return "3da4c6ff"
    elseif quality == 4 then
        return "9c64aeff"
    elseif quality == 5 then
        return "d07c44ff"
    elseif quality == 6 then 
        return "ffeb1eff"
    else
        return "ffffffff"
    end
end

function getColorDialogByQuality(quality)
    if quality == 1 then
        return "119043"
    elseif quality == 2 then
        return "119044"
    elseif quality == 3 then
        return "119045"
    elseif quality == 4 then
        return "119046"
    elseif quality == 5 then
        return "119047"
    elseif quality == 6 then
        return "119048"
    else
        return "119043"
    end 
end

function getRGBByQuality(quality)
    if quality == 1 then
        return cc.c3b(255,255,255) --白
    elseif quality == 2 then
        return cc.c3b(132,233,170) --绿
    elseif quality == 3 then
        return cc.c3b(61,164,198) --蓝
    elseif quality == 4 then
        return cc.c3b(156,100,174) --紫
    elseif quality == 5 then
        return cc.c3b(208,124,68) --cheng
    elseif quality == 6 then 
        return cc.c3b(236,220,170) --jin
    else
        return cc.c3b(255,255,255)
    end
end

function createGCMRewardByRewardAdd(arr, skipAni)
    skipAni = skipAni or false

    for k, v in ipairs(arr) do
        if v.type and v.value and v.value.itemId and v.value.rewardAdd then
            local nCount = 0
            if not v.value.count then
                local info = ToolController:call("getToolInfoByIdForLua", tonumber(v.value.itemId))
                nCount = info:call("getCNT") or 0
                v.value.count = tostring(nCount + tonumber( v.value.rewardAdd ))
            end
        end
    end
    dump(arr, "createGCMRewardByRewardAdd")
    GCMRewardController:call("retReward2", luaTableToArray(arr), not skipAni)
end

function createACommonProgressView(rewardArr, process, getRewardFunc, viewWidth)
    if not rewardArr or #rewardArr == 0 then
        return
    end
    dump(rewardArr, "createACommonProgressView:prcess="..(process or 0))
    process = process or 0
    viewWidth = viewWidth or 600

    local data = {}
    for k, v in pairs(rewardArr or {}) do
        local one = {
			reward = v.reward,
			-- state = v.has_got,
			target = v.target,
            curPro = tonumber(process),
            dontGetRewardButShow = v.dontGetRewardButShow,
            canReward = v.canReward,
            cantRewardTips = v.cantRewardTips,
            specialItem = v.specialItem,
            displayDesc = v.displayDesc
        } 
        if tonumber(process) >= tonumber(v.target) then
            if v.gained then
                one.state = "1"
            else
                one.state = "2"
            end
        else
            if v.gained then
                one.state = "3"
            else
                one.state = "0"
            end
        end
        if getRewardFunc then
            one.getRewardFunc = function()
                getRewardFunc(v)
            end
        end

        table.insert(data, one)
	end

	if #(data) > 0 then
		table.sort(
			data,
			function(a, b)
				return tonumber(a.target) < tonumber(b.target)
			end
		)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end

    local _view = Drequire("game.CommonPopup.CommonProgressView").create(data, viewWidth)

    return _view
end

function getNodeRealShowRect(node)
    if not node then
        return cc.rect(0, 0, 0, 0)
    end

    local size = node:getContentSize()
    local children = node:getChildren()
    if children and #children > 0 then
        local lb = ccp(0, 0)
        local rt = ccp(size.width, size.height)

        for i = 1, #children do
            if children[i] then
                local rect1 = getNodeRealShowRect(children[i])
                lb.x = math.min(lb.x, rect1.x)
                lb.y = math.min(lb.y, rect1.y)
                rt.x = math.min(rt.x, rect1.x + rect1.width)
                rt.y = math.min(rt.y, rect1.y + rect1.height)
            end
        end
        return cc.rect(lb.x, lb.y, rt.x - lb.x, rt.y - lb.y)
    else
        local anchor = node:getAnchorPoint()
        local pos = node:getPosition()

        local x = pos.x - anchor.x * size.width
        local y = pos.y - anchor.y * size.height
        -- local dx = x + size.width
        -- local dy = y + size.height

        return cc.rect(x, y, size.width, size.height)
    end
end


function getStarNode(starNum, direction)
    local starNode = cc.Node:create()
    for index = 1, starNum do
        local star = CCLoadSprite:createSprite("ICON_xingxing01.png")
        local particle1 = ParticleController:call("createParticle", "UIGlowLoop_1")
        local particle2 = ParticleController:call("createParticle", "UIGlowLoop_2")
        local x, y = 0, 0
        if direction == SCROLLVIEW_DIR_HORIZONTAL then
            x = (index - 1) * 50 + 25
            y = 25
        elseif direction == SCROLLVIEW_DIR_VERTICAL then
            x = 25
            y = (-index + 1) * 50 - 25
        end
        star:setPosition(x, y)
        particle1:setPosition(x, y)
        particle2:setPosition(x, y)
        starNode:addChild(star)
        starNode:addChild(particle1)
        starNode:addChild(particle2)
    end
    return starNode
end

function replaceRichText(text, str, tag, horizonCenterAlign, horizonRightAlign)
    tag = tag or 666
    
    text:setString(str)
    text:setVisible(false)

    if horizonCenterAlign == nil then horizonCenterAlign = false end
    if horizonRightAlign == nil then horizonRightAlign = false end
    
    local x, y = text:getPosition()
    local parent = text:getParent()
    local anchor = text:getAnchorPoint()
    local size = text:getContentSize()

    parent:removeChildByTag(tag)

    local richText = IFHyperlinkText:call("create", str, size, horizonCenterAlign, horizonRightAlign)
    if richText then
        richText:setAnchorPoint(anchor)
        richText:setPosition(x, y)
        richText:ignoreAnchorPointForPosition(false)
        richText:setTag(tag)
        parent:addChild(richText)
    end

    return richText
end

local TAG_LOADING = 6868
function addLoadingAni(node)
    if not node then return end

    removeLoadingAni(node)

	local icon = CCLoadSprite:call("createSprite", "loading_1.png")
    icon:setAnchorPoint(ccp(0.5, 0.5))
    icon:setTag(TAG_LOADING)

    local size = node:getContentSize()
	icon:setPosition(ccp(size.width / 2, size.height / 2))

	local rotateAction = cc.RotateTo:create(0.5, 720)
	local rotateForever = cc.RepeatForever:create(rotateAction)
	icon:runAction(rotateForever)
    node:addChild(icon)
end

function removeLoadingAni(node)
    if not node then return end

    node:removeChildByTag(TAG_LOADING)
end

function getRewardItemNode(reward, itemWidth, touchEnable, speNum)
    local isPad = CCCommonUtilsForLua:isIosAndroidPad()

    local itemNode = cc.Node:create()
    local numBg = CCLoadSprite:createSprite("W_tongyongjianbian01.png")
    numBg:setColor(cc.c3b(0, 0, 0))
    numBg:setScale(1, 0.8)
    numBg:setFlipX(true)
    numBg:ignoreAnchorPointForPosition(false)
    numBg:setAnchorPoint(ccp(1, 0))
    numBg:setPosition(itemWidth / 2, -itemWidth / 2)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 14, cc.size(0.0,0))
    numLabel:setAnchorPoint(ccp(1, 0))
    numLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
    numLabel:setPosition(itemWidth / 2, -itemWidth / 2)
    numLabel:ignoreAnchorPointForPosition(false)

    local picNode = cc.Node:create()
    itemNode:addChild(picNode)
    itemNode:addChild(numBg)
    itemNode:addChild(numLabel)

    local _num = atoi(reward.num)
    LibaoCommonFunc.createDataItemTouchNode(
        {
            itemData = {
                            type = reward.type,
                            itemId = atoi(reward.id),
                            num = _num,
                            desScale = isPad and 1.8 or 1,
                        },
            iconNode = picNode,
            iconSize = itemWidth - 4,
            numLabel = numLabel,
            beTouch = touchEnable,
        }
    )
    if speNum and _num > 9999 then
        numLabel:setString("X" .. CC_ITOA_K(_num)) 
    end
    return itemNode
end

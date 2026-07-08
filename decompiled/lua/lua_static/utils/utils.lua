-- @Author: tangwen
-- @Desc:   全局工具表
-- @Note:   None

utils = {}


require "utils.math"
require "utils.string"
require "utils.table"
require "utils.stable_sort"

utils.colorKeyMap = require("utils.colorMap")

require "utils.condUtils"
require "utils.log"
-- require "utils.event"
-- require "utils.cdLabel"

local SecondsPerDay = 86400

function _gShowLuaError(error)
    -- dump(error, "_gShowLuaError error is:")
    local dict = CCDictionary:create() 
    dict:setObject(CCString:create("showLuaError"), "name")
    dict:setObject(CCString:create(error), "error")
    LuaController:call("getNotifyInLua", dict)
end

--make size1 scale to put in size2
function utils.sizeAdaptTo( size1,size2 )
    local sx = size1.width / size2.width
    local sy = size1.height / size2.height
    local s = math.max(sx,sy)
    s = math.max(s,0.00001)
    return 1 / s
end

function utils.handler(target, selector, param)
    assert(selector, "selector can't be nil")
    if target then
        return function(...) return selector(target, param, ...) end
    else
        return function(...) return selector(param, ...) end
    end
end

function utils.handler2(target, selector, param, param2)
    assert(selector, "selector can't be nil")
    if target then
        return function(...)  return selector(target, param, param2, ...) end
    else
        return function(...) return selector(param, param2, ...) end
    end
end

function utils.getSafeSprite( spriteFrameName,defaultFrameName )
    local picFrame = CCLoadSprite:call("getSF", spriteFrameName)
    return picFrame and cc.Sprite:createWithSpriteFrame(picFrame) or CCLoadSprite:call("createSprite", defaultFrameName),not picFrame
end

function utils.getWelfareIntegrateIconSafeSprite(spriteFrameName)
    return utils.getSafeSprite(spriteFrameName, "Ativity_iconLogo_12.png")
end

function utils.getSafeSpriteFrame( spriteFrameName,defaultFrameName )
    local picFrame = CCLoadSprite:call("getSF", spriteFrameName)
    return picFrame or CCLoadSprite:call("getSF", defaultFrameName)
end

function utils.getEventClass(  )
    if not utils.event then
        require ("utils.event")
    end
    return utils.event
end

function utils.getMarchArmyNodeClass(  )
    if not utils.marchArmyNode then
        require ("utils.marchArmyNode")
    end
    return utils.marchArmyNode
end

function utils.getReqMultiRewardClass(  )
    if not utils.reqMultiReward then
        Drequire ("utils.reqMultiReward")
    end
    return utils.reqMultiReward
end

function utils.getReqMultiRewardImplClass(  )
    if not utils.reqMultiRewardImpl then
        Drequire ("utils.reqMultiReward")
    end
    return utils.reqMultiRewardImpl
end

function utils.getPopupViewExClass(  )
    if not utils.PopupViewEx then
        require ("utils.PopupViewEx")
    end
    return utils.PopupViewEx
end

function utils.getAutoManageClass(  )
    if not utils.autoManageClass then
        require ("utils.autoManageClass")
    end
    return utils.autoManageClass
end

function utils.getFreeTimeButtonClass(  )
    if not utils.freeTimeButton then
        Drequire ("utils.freeTimeButton")
    end
    return utils.freeTimeButton
end

function utils.getExtendClass( extendName,Drequire_flag )
    if not utils[extendName] then
        Drequire("utils."..extendName)
    end
    return Drequire_flag and Drequire("utils."..extendName) or utils[extendName]
end

function utils.init(  )
    
end

--兼容现有用法
function utils.dump( tbl,msg )
    utils.log.v('',(msg or '') .. '%s',tbl)
end

function utils.getMultiSelectItemClass(  )
    if not utils.multiSelectItem then
        Drequire ("utils.multiSelectItem")
    end
    return utils.multiSelectItem
end

--[[
    获取某月的天数
    @param1 : timeStamp 时间cuo 可以是 {year=2019,month=12} 的表
]]
function utils.getMonthDays( timeStamp )
    local tb = nil
    if type(timeStamp) == "nil" or type(timeStamp) == "number" then
        timeStamp = timeStamp or GlobalData:call("getTimeStamp")
        tb = {year=os.date("!%Y",timeStamp),month=os.date("!%m",timeStamp)+1,day=0}
    else
        tb = {year=timeStamp.year,month=timeStamp.month+1,day=0}
    end
    
    local td = os.date("!%d",os.time(tb) - 1 )
    return td
end

function utils.getNextDaySecs(  )
    local timeStamp = utils.timeNow()
    local zero_t = utils.trimTimeStampToZero(timeStamp)
    local next_day = zero_t + SecondsPerDay
    return zero_t + next_day - timeStamp
end

function utils.getDelayAction( dt, cb )
    assert(dt)
    assert(cb)
    return cc.Sequence:create(cc.DelayTime:create(dt),cc.CallFunc:create(cb))
end

function utils.getActionEndDelay( dt, cb )
    assert(dt)
    assert(cb)
    return cc.Sequence:create(cc.CallFunc:create(cb),cc.DelayTime:create(dt))
end

function utils.getUpDownAction( px,pyUp,pyDown,dt, ampti )
    dt = dt or 0.5
    ampti = ampti or 5
    local moveBy = cc.MoveTo:create(dt, ccp(px, pyUp))
    local moveRBy = cc.MoveTo:create(dt, ccp(px, pyDown))
    local fadeAction = cc.Sequence:create(moveBy, moveRBy)
    local fadeForever = cc.RepeatForever:create(fadeAction)
    return fadeForever
end

function utils.getShakeAction(sdt, dtShake )
    sdt = sdt or 0.1
    dtShake = dtShake or 2
    local rt0 = cc.RotateTo:create(0.01, 0)
    local rt1 = cc.RotateTo:create(sdt, 15)
    local rt2 = cc.RotateTo:create(sdt, -30)
    local rt3 = cc.RotateTo:create(sdt, 22)
    local rt4 = cc.RotateTo:create(sdt, -14)
    local rt5 = cc.RotateTo:create(sdt, 7)
    local dt = cc.DelayTime:create(dtShake)
    local seq = cc.Sequence:create(rt0, rt1, rt2, rt3, rt4, rt5, dt)
    local shakeForever = cc.RepeatForever:create(seq)
    return shakeForever
end

function utils.trimTimeStampToZero( timeStamp )
    assert(timeStamp)
    return timeStamp - timeStamp % SecondsPerDay
end

function utils.timeNow(  )
    return GlobalData:call("getTimeStamp")
end


function utils.time2_m_d( timeStamp )
    assert(timeStamp)
    return string.lstrip(os.date("!%m.%d", timeStamp),'0')
end

function utils.jsonDecode( jsonStr )
    local json = require("CommonLib.dkjson")
    local data = json.decode(jsonStr)
    assert(data,'wrong json format')
    return data
end

--[[
@brief 创建整数枚举
@param arrFieldInfos 包含字段信息的数组类型表
@note arrFieldInfos中的一个元素为{ strFiledName, nFieldValue }, 如不指定字段值，则nFieldValue为nil
]]
function utils.toNumberEnum(arrFieldInfos, delta)
    local enum = {}
    local info = nil
    local lastValue = -1
    for i = 1, #arrFieldInfos do
        info = arrFieldInfos[i]
        local name = info[1]    -- 第一个为字段名
        local value = info[2]   -- 第二个为字段值
        if value ~= nil then
            enum[name] = value
            lastValue = value
        else
            enum[name] = lastValue + (delta or 1)
            lastValue = lastValue + (delta or 1)
        end
    end
    return enum
end

function utils.numberToBool( number )
    return number ~= 0 and true or false
end

--[[
    游戏数据相关
]]

function utils.getSelfUid(  )
    return GlobalData:call("getPlayerInfo"):getProperty("uid")
end

function utils.getTerritoryId( )
    local selfTerritoryId = ""
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if playerInfo and playerInfo:call("isInAlliance") then
        selfTerritoryId = playerInfo:call("getAllianceId")
    end
    return selfTerritoryId
end


   
   
--[[
    ui 相关
]]
function utils.setBox( boxRoot,isVisible,isAnimate,tmpPath )
    assert(boxRoot)
    boxRoot:setVisible(isVisible)
    if isVisible then
        local icon = boxRoot.m_boxIcon
        if not icon then
            tmpPath = tmpPath or "ICON_baoxiang01.png"
            icon = CCLoadSprite:createSprite(tmpPath)
            boxRoot:addChild(icon)
            boxRoot.m_boxIcon = icon
        end
        boxRoot:stopAllActions()
        boxRoot:setRotation(0)

        local hdScale = 1.0
        boxRoot:setScale(1.0 * hdScale)

        CCCommonUtilsForLua:call("setSpriteGray", icon, not isAnimate)
        if isAnimate then
            local dely = cc.DelayTime:create(1.0)
            local scaleTo1 = cc.ScaleTo:create(0.2, 1.0 * hdScale + 0.1)
            local scaleTo2 = cc.ScaleTo:create(0.2, 1.0 * hdScale)
            local ro1 = cc.RotateTo:create(0.1, -7.5)
            local ro2 = cc.RotateTo:create(0.1, 7.5)
            local ro3 = cc.RotateTo:create(0.1, 0)

            local seq = cc.Sequence:create(scaleTo1, ro1, ro2, ro3, scaleTo2, dely)
            boxRoot:runAction(CCRepeatForever:create(seq))
        end
    end
end

function utils.attachCDForLabel( label,timeDuration,schedule_cb,timeStep,postfix,prefix,otherParams,timePostfix )
    timeDuration = timeDuration or 0
    local cdLabel = Drequire("utils.cdLabel")
    return cdLabel.create(label,tonumber(timeDuration),schedule_cb,timeStep,postfix,prefix,otherParams,timePostfix)
end

-- 常用参数：
-- innerText —— 必填，label
-- timeDuration,    持续时间或者结束时间。
-- schedule_cb,     回调
-- timeStep,
-- postfix,         时间 前置
-- prefix,          时间 置于label中间
-- otherParams,     其他参数
-- timePostfix      时间 后置
function utils.attachCDForLabelWithParam(param)
    local cdLabel = Drequire("utils.cdLabel")
    return cdLabel.createWithTable(param)
end

function utils.attachSlowIncForLabel( label,ui_ins,timeDuration,scale_delta )
    local incLabel = Drequire("utils.slowIncLabel")
    return incLabel.create(label,ui_ins,timeDuration,scale_delta)
end

function utils.attachSlowIncForLabelPre( label,ui_ins,timeDuration,scale_delta, prefix,m_oldValue)
    local incLabel = Drequire("utils.slowIncLabelPre")
    return incLabel.create(label,ui_ins,timeDuration,scale_delta, prefix,m_oldValue)
end

--[[
默认tableivew 是按bottomRight 方式放置的 nodeFlag 是按topLeft 方式放置
]]
function utils.adaptTableSize( tableView,nodeFlag )
    local px1,py1 = nodeFlag:getPosition()
    local px2,py2 = tableView:getPosition()

    local tw = px1 - px2
    local th = py1 - py2
    tableView:setViewSize(cc.size(tw,th))
    tableView:reloadData()
end

function utils.setFps( fpsNum )
    if LUA_DEBUG == 1 then
        local directorIns = cc.Director:getInstance()
        if fpsNum == 0 then
            cclog("=========== Pause Game ===========")
            directorIns:pause()
        else
            directorIns:setAnimationInterval( 1 / fpsNum)
        end
    end
end

--[[
]]
function utils.accessLocal( key,value,default )
    default = default or ''
    key = key .. utils.getSelfUid()
    if value then
        CCUserDefault:sharedUserDefault():setStringForKey(key, value)
        CCUserDefault:sharedUserDefault():flush()
    else
        return CCUserDefault:sharedUserDefault():getStringForKey(key, default)
    end
end

--[[
    查找算法
]]

--[[
@brief 对一个排序过的数组进行二分查找 
@param arr 要搜索的数组
@param comparator 比较器，格式为function comparator(current) end，如果目标在current前面请返回负数，在current后面请返回正数，目标就是current则返回0
@caution arr一定是要排序过的数组
]]
function utils.binarySearch(arr, comparator)
    local first = 1
    local last = table.maxn(arr)
    local middle = nil
    while first <= last do
        middle = math.floor((first + last) / 2)
        local r = comparator(arr[middle])
        if r < 0 then
            last = middle - 1
        elseif r == 0 then
            return arr[middle], middle
        else
            first = middle + 1
        end
    end
    
    return nil, -1
end

function utils.binarySearchRound(arr, comparator)
    local first = 1
    local last = table.maxn(arr)
    local lastDirLow = true
    local middle = nil
    while first <= last do
        middle = math.floor((first + last) / 2)
        local r = comparator(arr[middle])
        if r < 0 then
            last = middle - 1
            lastDirLow = false
        elseif r == 0 then
            return arr[middle], middle
        else
            first = middle + 1
            lastDirLow = true
        end
    end

    local index = (lastDirLow and middle) or middle - 1
    return arr[index], index , isAround
end

function utils.getDollarStr( gold_id, old_price )
    local item = nil
    if type(gold_id) == "string" then
        assert(not string.isNilOrEmpty(gold_id))
        local goldList = LiBaoController.getInstance():getGoldExchangeList()
        item = goldList and goldList[gold_id]
    else
        item = gold_id
    end
    
    if item then
        return LuaController:call("getDollarString", old_price and item.oldprice or item.dollar, old_price and "" or item.product_id)
    end
    return ""
end

--[[
    根据传入的multireward数据创建显示的物品图标水平方向,支持滑动
]]
function utils.getMultiRewardNode( rewardInfo,ui_cfg,touch_ev,otherParams)
    ui_cfg = ui_cfg or {570,"icon_kuang.png",
        94,120,1,{cc.c3b(65, 183, 40),18} }

    local viewSize_W,i_res,i_size,dx,ts,label_cfg,st_y = unpack(ui_cfg)
    viewSize_W = viewSize_W or 570
    i_res = i_res or "icon_kuang.png"
    i_size = i_size or 94
    dx = dx or 120
    ts = ts or 1
    st_y = st_y or 2

    local startPos = cc.p(i_size/2 + 5,(i_size/2 + st_y))
    local viewSize = cc.size(viewSize_W,i_size + 2 * st_y)

    local fc,fs
    if label_cfg then
        fc,fs = unpack(label_cfg)
    end

    local reward_num = #rewardInfo

    local tn = cc.ScrollView:create()
    
    tn:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    tn:setClippingToBounds(true)
    tn:setBounceable(true)

    local c_w = 2 * startPos.x + (reward_num - 1) *  dx
    viewSize.width = math.min(viewSize.width,c_w)
    tn:setViewSize(viewSize)
    tn:setContentSize(cc.size(c_w,viewSize.height))

    for i,v in ipairs(rewardInfo) do
        local iconNode = cc.Node:create()
        tn:addChild(iconNode)

        local sprNode = cc.Node:create()
        iconNode:addChild(sprNode,1)
        sprNode.__touch_ev = touch_ev

        iconNode.m_sprNode = sprNode

        iconNode:setPosition(cc.p(startPos.x + (i-1) * dx,
            startPos.y ))
        iconNode:setScale(ts)

        local icong_bg = utils.getSafeSprite(i_res,i_res)
        local icong_bg_size = icong_bg:getContentSize()
        iconNode:addChild(icong_bg)
        local i_scale = (i_size + 15) / icong_bg_size.width
        icong_bg:setScale(i_scale)

        local t_name = nil
        local num = type(v.value) == "string" and tonumber(v.value) or 0
        if v.value.num then
           num = tonumber(v.value.num)
        end
        if fc and fs and num > 0 then
            local name_bg = utils.getSafeSprite('Common666_frame_03.png',"Common666_frame_03.png")
            name_bg:setPosition(cc.p(i_size/2,-i_size/2))
            name_bg:setScaleX(1.5)
            name_bg:setAnchorPoint(cc.p(1,0))
            iconNode.m_nameBg = name_bg
            iconNode:addChild(name_bg,2)

            t_name = cc.LabelTTF:create()
            t_name:setColor(fc)
            t_name:setFontSize(fs)
            t_name:setPosition(cc.p(i_size/2,-i_size/2))
            t_name:setAnchorPoint(cc.p(1,0))
            iconNode.m_nameTxt = t_name
            iconNode:addChild(t_name,2)
        end

        otherParams = table.isNilOrEmpty(v.otherParams) and otherParams or v.otherParams
        LibaoCommonFunc.createRewardItemInfo(v, sprNode, i_size, nil, t_name, nil, true, nil, otherParams)
    end
    return tn
end

function utils.makeGoodsIcon( goodsId,num,goods_type,ui_cfg,otherParams )
    assert(goodsId)
    ui_cfg = ui_cfg or {"icon_kuang.png",
        94,1,{cc.c3b(65, 183, 40),18} }
    local i_res,i_size,ts,label_cfg = unpack(ui_cfg)

    i_res = i_res or "icon_kuang.png"
    local i_defaultRes = "icon_kuang.png"
    i_size = i_size or 94
    ts = ts or 1

    local fc,fs
    if label_cfg then
        fc,fs = unpack(label_cfg)
    end

    local iconNode = cc.Node:create()

    local sprNode = cc.Node:create()
    iconNode:addChild(sprNode,1)

    iconNode.m_sprNode = sprNode

    iconNode:setScale(ts)

    local icong_bg = utils.getSafeSprite(i_res,i_defaultRes)
    local icong_bg_size = icong_bg:getContentSize()
    iconNode:addChild(icong_bg)
    local i_scale = (i_size + 15) / icong_bg_size.width
    icong_bg:setScale(i_scale)
    iconNode.m_icong_bg = icong_bg
    -- icong_bg:setPosition(cc.p(-icong_bg_size.width/2,-icong_bg_size.height/2))

    local t_name = nil
    if fc and fs then
        t_name = cc.LabelTTF:create()
        t_name:setColor(fc)
        t_name:setFontSize(fs)
        t_name:setPosition(cc.p(i_size/2,-i_size/2))
        t_name:setAnchorPoint(cc.p(1,0))

        iconNode.m_nameTxt = t_name
        iconNode:addChild(t_name,2)
    end

    local v = nil
    if type(goodsId) == "table" then
        v = goodsId
    else
        v = {
            type = goods_type or "7",
            value = {
                id = goodsId,
                num = num or "1",
            },
            txtBg = true
        }
    end
    LibaoCommonFunc.createRewardItemInfo(v, sprNode, i_size, nil, t_name, nil, true, nil, otherParams)
    return iconNode
end

--[[
    解析宝箱数据
    tbl:服务器完整数据
    nowProgress:当前进度
    manulFunc:领奖函数,可空
    -- 以下传服务器数据的key值即可
    eachBoxScore:每一进度结点需要的积分
    eachBoxReward:每一结点可领的奖励
    boxState:当前已经开过的宝箱
]]
function utils.parseBoxProgressData( tbl,nowProgress,manulFunc,eachBoxScore,eachBoxReward,boxState,boxIcon,otherParams )
    if table.isNilOrEmpty( tbl ) then
        return {}
    end
    eachBoxScore = eachBoxScore or "index2Score"
    eachBoxReward = eachBoxReward or "index2Reward"
    boxState = boxState or "processBoxStr"
    boxIcon = boxIcon or "index2Icon"

    local emp_str_check = {eachBoxScore,eachBoxReward}
    for _,v in ipairs(emp_str_check) do
        if string.isNilOrEmpty( tbl[v] ) then
            return {}
        end
    end


    nowProgress = tonumber(nowProgress) or 0

    local disable_number_unit = otherParams and otherParams.disable_number_unit

    local iconInfo = tbl[boxIcon]
    local iconInfo_cvt = nil
    if not string.isNilOrEmpty(iconInfo) then
        iconInfo_cvt = {}
        local st = string.splitNSep(iconInfo,"|;")
        for i,v in ipairs(st) do
            iconInfo_cvt[tonumber(v[1])] = v[2]
        end
    end


    local scoreInfo = string.splitNSep(tbl[eachBoxScore],"|;")
    local rewardInfo = string.splitNSep(tbl[eachBoxReward],"|;")
    assert(#scoreInfo == #rewardInfo,"why the score and reward is not equal?")

    local lastBoxScore = scoreInfo[#scoreInfo][2]
    local maxProcess = tonumber(lastBoxScore)

    local pro_arr = nil
    if not string.isNilOrEmpty(tbl[boxState]) then
        pro_arr = string.split(tbl[boxState],";")
    end

    --0,不可领，灰色；1,已领取；2,可领取，金色
    local data = {}
    for i, v in ipairs(scoreInfo) do
        local br = rewardInfo[i]
        local one = {
            reward = br[2], 
            target = v[2], 
            curPro = nowProgress, 
            maxPro = maxProcess,
            cornerStyle = not not (iconInfo_cvt),
            cornerItem = iconInfo_cvt and iconInfo_cvt[i] or nil,
            disable_number_unit = disable_number_unit
        }
        if pro_arr and table.contains(pro_arr,v[1]) then
            one.state = "1"
        elseif tonumber(v[2]) <= tonumber(nowProgress) then
            if not manulFunc then
                one.state = "1"
            else
                one.state = "2"
            end
        else
            one.state = "0"
        end
        table.insertWithSort(data, one, function ( f,s )
            return tonumber(f.target) < tonumber(s.target)
        end)
    end

    if data and #(data) > 0 then
        local len = #(data)
        for i = 1, len do --插入bottom数据
            data[i]._boxIndex__ = i
            data[i].getRewardFunc = manulFunc and utils.handler(nil,manulFunc,data[i]) or function (  )
                
            end

            if i == 1 then
                data[1].bottom = "0"
            else
                data[i].bottom = data[i - 1].target
            end
        end
    end
    return data
end

function utils.lengthBetween2DotsLeValue( p1,p2,value )
    return cc.pGetLengthSq(cc.pSub(p2,p1)) <= value * value
end

function utils.getItemNameByItemId( itemId )
    itemId = tonumber(itemId)
    assert(itemId,'invalid itemId ' .. itemId)
    if itemId > 0 then
        local tinfo = ToolController:call("getToolInfoForLua", itemId)
        if tinfo == nil then
            return
        end
        return tinfo:call("getName"),tinfo
    end
end

function utils.setAnchorPointFixedPos( ret,an_p )
    local oriAnchor = ret:getAnchorPoint()
    if oriAnchor.x == an_p.x and oriAnchor.y == an_p.y then
        return
    end

    if not ret.getContentSize then
        return
    end
    
    local curx,cury = ret:getPosition()
    local c_size = ret:getContentSize()
    
    local dx = (an_p.x - oriAnchor.x) * c_size.width
    local dy = (an_p.y - oriAnchor.y) * c_size.height
    ret:setAnchorPoint(an_p)
    ret:setPosition(cc.p(curx + dx,cury + dy))
end

function utils.resetItemIcon( spr,itemId )
    if not spr or not itemId then
        return
    end

    local icon = string.find(itemId,'.png') and itemId or CCCommonUtilsForLua:call("getIcon", tostring(itemId))
    local picFrame = utils.getSafeSpriteFrame( icon, "blankFrame.png" )
    if picFrame then
        spr:setSpriteFrame(picFrame)
    end
end

function utils.getCCValue( ccValue, ccKey )
    if ccValue and type(ccValue) == "userdata" then
        local cv = tolua.cast(ccValue, ccKey)
        return cv and cv:getValue()
    end
end

function utils.flyHint( msg )
    if LUA_DEBUG == 1 then
        CCCommonUtilsForLua:call("flyHint", "", "", msg or "")
    end
end

--just for test visible area
function utils.showALayout( tn,size1,tc )
    if tn.m_debugLayout__ then
        tn.m_debugLayout__:removeFromParentAndCleanup( true )
        tn.m_debugLayout__ = nil
    end
    tc = tc or 1
    local test_color = {cc.c4b(0xFF, 0, 0, 0xFF/2),cc.c4b(0, 0xFF, 0, 0xFF/2),cc.c4b(0, 0, 0xFF, 0xFF/2)}
    tc = test_color[(tc - 1) % #test_color + 1]
    
    local layerLeft = cc.LayerColor:create(tc, size1.width, size1.height)
    tn:addChild(layerLeft)
    tn.m_debugLayout__ = layerLeft
end

function utils.isFlagActive( node, mem_name, dt )
    dt = dt or 1
    mem_name = mem_name or "defaultFlag"
    mem_name = "__flag_" .. mem_name
    local prev_state = node[mem_name]
    if not prev_state then
        node[mem_name] = true
        node:runAction(utils.getDelayAction(dt,function (  )
            node[mem_name] = false
        end))
    end

    return prev_state
end

function utils.delayClickBtn( btn,dt,need_grey )
    dt = dt or 1
    local prev_state = btn.m_click_state__
    if not prev_state then
        btn.m_click_state__ = true
        if need_grey and btn.setEnabled then
            btn:setEnabled( false )
        end
        btn:runAction(utils.getDelayAction(dt,function (  )
            btn.m_click_state__ = false
            if need_grey and btn.setEnabled then
                btn:setEnabled( true )
            end
        end))
    end

    return prev_state
end

function utils.requestServer(protoName,paramArg,localArg,callback,need_wait,failCallback,errorCallBack)
    local TempCmd__ = utils.TempCmd__
    if not TempCmd__ then
        TempCmd__ = class("TempCmd__", LuaCommandBase)
        utils.TempCmd__ = TempCmd__
    end

    local ret = TempCmd__.new()
    ret:initWithName(protoName)
    if not table.isNilOrEmpty(paramArg) then
        for i,v in ipairs(paramArg) do
            ret:putParam(v[1],v[2])
        end
    end
    -- ret.errorCallBack = function(tbl)
      
    --      if errorCallBack then 
    --         errorCallBack(tbl)
    --      end 
    -- end  
    if  errorCallBack then 
        
        ret:setErrorCallBack(errorCallBack)
    end 
    
    ret.handleReceive = function ( retSelf,dict )
        local tbl, params = ret:parseMsg(dict)
        if type(tbl) == "boolean" then
            xpcall(function()
                    if failCallback then
                        failCallback()
                    end
                end,
                _gShowLuaError)
            if need_wait then
                GameController:call("getInstance"):call("removeWaitInterface")
            end
            return tbl
        end

        if ret.__had__handle_ then
            return ret.__had__handle_
        end
        ret.__had__handle_ = tbl

        if need_wait then
            GameController:call("getInstance"):call("removeWaitInterface")
        end

        tbl.__localArg__ = localArg
        -- if callback then
        --     callback(tbl, params)
        -- end
        xpcall(function()
                if callback then 
                    callback(tbl, params)
                end
            end, 
            _gShowLuaError)
        return true
    end

    if need_wait == true then
        GameController:call("getInstance"):call("showWaitInterface")
    elseif need_wait then
        GameController:call("getInstance"):call("showWaitInterface1",need_wait)
    end
    ret:send()
end

utils.requestServerMap = {}

SEND_TIME_OUT = 2

function utils.requestServerSync( protoName,paramArg,localArg,otherIntKey,callback,need_wait, failCallback)
    
        local mapKey =  (otherIntKey == nill) and  string.format("%s_%d",protoName,0) or string.format("%s_%d",protoName,otherIntKey)
        local sendTime = os.time()
        local requsetCmd =  utils.requestServerMap[mapKey]
        if  requsetCmd == nil or sendTime - requsetCmd  > SEND_TIME_OUT then
             utils.requestServerMap[mapKey] = sendTime      
        else 
            return  
        end
    local TempCmd__ = utils.TempCmd__
    
    if not TempCmd__ then
        TempCmd__ = class("TempCmd__", LuaCommandBase)
        utils.TempCmd__ = TempCmd__
    end

    local ret = TempCmd__.new()
    ret:initWithName(protoName)
    if not table.isNilOrEmpty(paramArg) then
        for i,v in ipairs(paramArg) do
            ret:putParam(v[1],v[2])
        end
    end

   
    ret.handleReceive = function ( retSelf,dict )
        
       print("收到协议")
       utils.requestServerMap[mapKey] = nil 
        local tbl, params = ret:parseMsg(dict)
        if type(tbl) == "boolean" then
            xpcall(function()
                    if failCallback then
                        failCallback()
                    end
                end,
                _gShowLuaError)
            if need_wait then
                GameController:call("getInstance"):call("removeWaitInterface")
            end
            return tbl
        end

        if ret.__had__handle_ then
            return ret.__had__handle_
        end
        ret.__had__handle_ = tbl

        if need_wait then
            GameController:call("getInstance"):call("removeWaitInterface")
        end

        tbl.__localArg__ = localArg
        -- if callback then
        --     callback(tbl, params)
        -- end
        xpcall(function()
                if callback then 
                    callback(tbl, params)
                end
            end, 
            _gShowLuaError)
        return true
    end

    if need_wait == true then
        GameController:call("getInstance"):call("showWaitInterface")
    elseif need_wait then
        GameController:call("getInstance"):call("showWaitInterface1",need_wait)
    end
    ret:send()
end


function utils.debugRequestServer( protoName,paramArg,localArg,callback,need_wait, failCallback,errorCallBack)
    local TempCmd__ = utils.TempCmd__
    if not TempCmd__ then
        TempCmd__ = class("TempCmd__", LuaCommandBase)
        utils.TempCmd__ = TempCmd__
    end

    local ret = TempCmd__.new()
    ret:initWithName(protoName)
    if not table.isNilOrEmpty(paramArg) then
        for i,v in ipairs(paramArg) do
            ret:putParam(v[1],v[2])
        end
    end
    
    if  errorCallBack then 
        
        ret:setErrorCallBack(errorCallBack)
    end 

    
    ret.handleReceive = function ( retSelf,dict )
        local tbl, params = ret:parseMsg(dict)
        if type(tbl) == "boolean" then
                if failCallback then
                    failCallback()
                end
            if need_wait then
                GameController:call("getInstance"):call("removeWaitInterface")
            end
            return tbl
        end

        if ret.__had__handle_ then
            return ret.__had__handle_
        end
        ret.__had__handle_ = tbl

        if need_wait then
            GameController:call("getInstance"):call("removeWaitInterface")
        end

        tbl.__localArg__ = localArg
        if callback then
            callback(tbl, params)
        end
        return true
    end

    if need_wait == true then
        GameController:call("getInstance"):call("showWaitInterface")
    elseif need_wait then
        GameController:call("getInstance"):call("showWaitInterface1",need_wait)
    end
    ret:send()
end

function utils.createSpine( skinname,actname,atlasname )
    if not skinname then
        return
    end

    local isReady,json,atlas = utils.isSpineResReady( skinname,atlasname )
    if isReady then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            if actname then
                animationObj:setAnimation(0, actname, true) --初始状态都是待机
            end
            return animationObj
        end
    end
end

function utils.isAppVersionBigThan( specifyVer )
    local now_ver = GlobalData:call("shared"):getProperty("version")

    local arr1 = string.split(specifyVer,'.')
    local arr2 = string.split(now_ver,'.')
    local arr1Len = #arr1
    local arr2Len = #arr2
    local minLen = math.min(arr1Len,arr2Len)
    for i=1,minLen do
        if tonumber(arr2[i]) > tonumber(arr1[i]) then
            return true
        end
    end
    return false
end

function utils.attachAdaptLabel( tLabel,strValue,fs )
    local ts = tLabel:getContentSize()
    local tcolor = tLabel:getColor()
    local resLabel = utils.getExtendClass("adaptLabelTTF").create(strValue,ts,{tcolor,fs})
    local tt = tLabel
    tt:setVisible(false)
    local tx,ty = tt:getPosition()
    local pa = tt:getParent()
    pa:addChild(resLabel)
    resLabel:setPosition(cc.p(tx,ty))
    return resLabel
end

function utils.isSpineResReady( skinname,atlasname )
    atlasname = atlasname or "sk_" .. skinname
    local fileUtils = cc.FileUtils:getInstance()
    local wpath = fileUtils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = string.format("%sskinparticle/%s.json",dpath,skinname)
    local atlas = string.format("%s%s.atlas",dpath,atlasname)
    return fileUtils:isFileExist(json) and fileUtils:isFileExist(atlas),json,atlas
end
function utils.createParByIndex(index,parent1,parent2)
    local FUNC = Drequire("utils.luaEffect.CommonParticle"):getCommonParFunc()
    if FUNC[index] and type(FUNC[index]) == "function" then
         return FUNC[index](parent1,parent2)
    end
    
end
function utils.createShaderByIndex(index,param,parent)
    local FUNC = Drequire("utils.luaEffect.CommonShader"):getCommonShaderFunc()
    if FUNC[index] and type(FUNC[index]) == "function" then
         return FUNC[index](param,parent)
    end
    
end


function utils.makeControlBtn( param,callback )
    local pic_png,btnSize,fontSize,initTxt,delayDt = unpack(param or {})
    pic_png = pic_png or "blankFrame.png"
    -- btnSize = btnSize or cc.size(100,100)
    fontSize = fontSize or 22
    initTxt = initTxt or ""
    delayDt = delayDt or 1

    local btn = cc.ControlButton:create(initTxt, "Helvetica", fontSize)
    local btnFrame = utils.getSafeSpriteFrame(pic_png) and pic_png or "blankFrame.png"
    CCCommonUtilsForLua:call("setButtonSprite", btn, btnFrame)
    if btnSize then
        btn:setPreferredSize(btnSize)
    end
    btn:addHandleOfControlEvent(function ( pSender )
        if not pSender.m_hadTouched then
            return
        end

        if utils.delayClickBtn(pSender,delayDt) then
            return
        end

        if callback then
            callback(pSender)
        end
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    btn:addHandleOfControlEvent(function ( pSender,event_type )
        pSender.m_hadTouched = false
    end, cc.CONTROL_EVENTTYPE_DRAG_OUTSIDE)

    btn:addHandleOfControlEvent(function ( pSender,event_type )
        pSender.m_hadTouched = true
    end, cc.CONTROL_EVENTTYPE_TOUCH_DOWN)

    return btn
end

function utils.attachBgToLabel( label,... )
    return Drequire("utils.adaptLabeBg"):create(label,...)
    -- return utils.getExtendClass("adaptLabeBg"):create(label,...)
end

function utils.loadCCB( nodeIns,ccbiURL,contentSize )
    local proxy = cc.CCBProxy:create()
    local ccbNode = CCBReaderLoad(ccbiURL, proxy, nodeIns, nil, contentSize )
    if ccbNode == nil then
        dump("utils.loadCCB loadccb error " .. ccbiURL)
    end
    nodeIns:addChild(ccbNode)
    nodeIns.m_ccbNode = ccbNode
    return ccbNode
end

function utils.showHelp( msg,title )
    local params = {}
    params.title = title or getLang("176897")
    params.info = msg
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function utils.logTimeStamp( timeStamp )
    local t = os.date("*t",timeStamp)
    utils.dump( t, "logTimeStamp,,,," )
end

function utils.getIpadLayerSize1(  )
    return cc.size(640,852)
end

function utils._getDictValue(dict, key, defalutValue, method)
    local value = dict:objectForKey(key)
    if value and value[method] then
        local str = value[method](value)
        return str
    end

    return defalutValue
end

function utils.getDictStringValue(dict, key, defalutValue)
    return utils._getDictValue(dict, key, defalutValue, 'getCString')
end

function utils.getDictIntValue(dict, key, defalutValue)
    defalutValue = defalutValue or 0
    return utils._getDictValue(dict, key, defalutValue, 'intValue')
end

function utils.getDictKeyValue(dict, key, defalutValue)
    defalutValue = defalutValue or 0
    return utils._getDictValue(dict, key, defalutValue, 'getValue')
end

function utils.getLinkTextStr( dialog, value, size, colorDialog, colorValue )
    if not dialog then
        return nil
    end
    local length = string.len(dialog)
    local pos = string.find(dialog, '{0}')
    if not pos then
        pos = length
    end
    local tableContent = {'<s ',size,'><c ',colorDialog,'>',string.sub(dialog, 1, pos-1),'<c ',colorValue,'>' , value , '<c ',colorDialog,'>'}
    local str = table.concat(tableContent, '')
    if pos+3 < length then
        str = str..string.sub(dialog, pos+3)
    end
    return str
end


function utils.getAvalidbleLibao( libao_num )
    local all_libaos = LiBaoController.getInstance():getGoldExchangeList()
    local all_kes = table.keys( all_libaos )
    local sb_keys = table.sub( all_kes, 1, libao_num )
    local r = {}
    for i,v in ipairs(sb_keys) do
        table.insert(r,all_libaos[v])
    end
    return r
end

-- 检查一个服务器发下来的次数是否为有限次数
function utils.tellLimitTimes( number )
    local n = tonumber(number)
    if n then
        return n < 0x7fffffff
    end

    return false
end

--分割数字 sig 按千分(默认) 与 utilityFunc CC_CMDITOA 效果相同 但效率更高 分隔过程产生更少的临时字符串
function utils.splitNum( num , sig )
    sig = sig or 3

    num = tonumber(num)
    num = math.floor(num)
    local numStr = tostring(num)
    
    local byteArr = {string.byte(numStr,1,-1)}

    local t = 0
    for i=#byteArr,1,-1 do
        t = t + 1
        if t >= sig then
            if byteArr[i-1] then
                table.insert(byteArr,i,string.byte(","))
                t = 0
            end
        end
    end

    return string.char(unpack(byteArr))
end

-- 异或运算
function utils.xor(a,b)
    a = a==1 or a == true   -- to accept nil, 1, 0, true or false
    b = b==1 or b == true   -- to accept nil, 1, 0, true or false
    return not( not( a and not( a and b ) ) and not( b and not( a and b ) ) )
end

-- 显示奖励 此奖励已被服务器推送到背包了
function utils.flyRewardAfterPushed( itemArray, showBg)
    if showBg == nil then
        showBg = true --展示背景就不能连点
    end
    local rwdArr = luaToArray(itemArray)
    PortActController:call("flyReward", rwdArr, showBg)

    local r = {}
    for _,v in ipairs(itemArray) do
        local add_num = tostring(tonumber(v.value.rewardAdd) * tonumber(v.value.itemNum or '1'))
        table.insert(r,string.join( ' ', 
            v.value.itemName or utils.getItemNameByItemId( v.value.itemId ),
            '+',add_num ))
    end
    CCCommonUtilsForLua:call("flyHint", "", "", table.concat(r,'  '))
end

function utils.convertToNodeCoord( dst_node,src_node )
    local pa = src_node:getParent(  )
    return dst_node:convertToNodeSpace(pa:convertToWorldSpace(cc.p(src_node:getPosition(  ))))
end

function utils.tryStartLuaDebug(  )
    local targetPlatform = cc.Application:getInstance():getTargetPlatform()
    if (1 == IS_IPHONE_SIMULATOR) and (1 == LUA_DEBUG) and (targetPlatform == cc.PLATFORM_OS_IPHONE or targetPlatform == cc.PLATFORM_OS_IPAD) then
        -- local breakSocketHandle, debugXpCall = require("LuaDebug")("localhost", 8818)
        -- CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(breakSocketHandle, 0.3, false)
        --如果已经存在 __G__TRACKBACK__ 请将 debugXpCall 直接加入 __G__TRACKBACK__ 即可
        --__G__TRACKBACK__ 方法不是必须 debugXpCall是实现的是在lua 脚本调用错误时进行代码错误定位
        -- local status, msg = xpcall(main, __G__TRACKBACK__)
         
        -- 以下可以保证LuaPanda只在开发环境才会启动，因为只有开发环境才会安装LuaPanda插件，线上没有LuaPanda，因此pcall会失败
        local success, result = pcall(function()
            require("LuaPanda").start("127.0.0.1",8818)
            local function LuaPandaPrint(...)
                local parts = {}
                for i = 1, select('#', ...) do
                    table.insert(parts, tostring(select(i, ...)))
                end
                local str = table.concat(parts, " ")
                LuaPanda.printToVSCode(str, 1, 2)
                RAW_PRINT(str)
            end
            RAW_PRINT = print
            print = LuaPandaPrint
        end)

        if not success then
            print("failed to launch LuaPanda")
        end
    end

end


function utils.isNewInnerCity()
    return CCCommonUtilsForLua:isFunOpenByKey("open_new_inner_city")
end 


function utils.attachBackFrom( node, viewName, back2name )

    if not back2name and viewName then
        back2name = require('game.controller.BackFromMgr').getInstance():getRecord(viewName)
    end

    if back2name then
        registerScriptObserver(node,function ( nodeIns,ref )
            local ref1 = ref and tolua.cast(ref, "CCString") or nil
            if ref1 then 
                local strTmp = ref1:getCString()
                if strTmp == 'UI_return' then
                    nodeIns.__close_by_btn__ = true
                    unregisterScriptObserver(nodeIns,"guide_index_change")
                end
            end
        end,"guide_index_change")
    
        local backCp = utils.getExtendClass('backFrom', true):create(node,viewName)
        node.__backCp__ = backCp
        backCp:setFrom(back2name)
    end
end

function utils.tryBuyDiamond(  )
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
    PopupViewController:call("addPopupView", view)
end

function utils.showRewardListView( tbl )
    tbl = tbl or {rewardId = "", reward = {}, btnName = getLang("101274"), titleName = getLang("102139")}
    tbl.btnName = tbl.btnName or getLang("101274")
    tbl.titleName = tbl.titleName or getLang("102139")
    local view = Drequire("commonView.RewardListShowView"):create(tbl)
	if not view then 
		return 
    end
    
    PopupViewController:call("addPopupView", view)
    return view
end

--根据坐标点获取士兵方向和翻转
function utils.getSoldierDirectionByPos(startPos, endPos)
    local direct,FlipX = "N", false
    local x = endPos.x - startPos.x
    local y = endPos.y - startPos.y
    local degree = 360 + math.atan2(y, x) * 180 / math.pi
    degree = degree % 360
    if(degree>=22.5 and degree<67.5) then
        direct = "NW"
        FlipX = true
    elseif(degree>=67.5 and degree<112.5) then
        direct = "N"
    elseif(degree>=112.5 and degree<157.5) then
        direct = "NW"
    elseif(degree>=157.5 and degree<202.5) then
        direct = "W"
    elseif(degree>=202.5 and degree<247.5) then
        direct = "SW"
    elseif(degree>247.5 and degree<292.5) then
        direct = "S"
    elseif(degree>292.5 and degree<337.5) then
        direct = "SW"
        FlipX = true
    else
        direct = "W"
        FlipX = true
    end   
    return direct, FlipX
end

-- 计算贝塞尔曲线上的点
-- 参数:
--   start: 起点坐标 {x, y}
--   endPt: 终点坐标 {x, y}
--   segments: 中间点数量（曲线上的总点数为segments + 2）
--   curvature: 曲率参数（>0 向上弯曲，<0 向下弯曲，绝对值越大弯曲越明显）
-- 返回: 曲线上的点列表 {{x0,y0}, {x1,y1}, ..., {xn,yn}}
function utils.calculateCurvedBezier(start, endPt, segments, curvature)
    -- 设置默认参数
    segments = segments or 10  -- 默认10个中间点
    curvature = curvature or 0.5  -- 默认曲率
    
    local x0, y0 = start.x, start.y
    local x3, y3 = endPt.x, endPt.y
    
    -- 计算起点到终点的中点
    local midX = (x0 + x3) / 2
    local midY = (y0 + y3) / 2
    
    -- 计算与起点到终点连线垂直的方向向量
    -- 这将用于确定控制点的位置，创建弧度
    local dx = x3 - x0
    local dy = y3 - y0
    local perpDx = -dy  -- 垂直方向x分量
    local perpDy = dx   -- 垂直方向y分量
    
    -- 归一化垂直向量并应用曲率
    local len = math.sqrt(perpDx^2 + perpDy^2)
    if len > 0 then
        perpDx = perpDx / len * curvature
        perpDy = perpDy / len * curvature
    end
    
    -- 计算控制点（三阶贝塞尔曲线需要两个控制点）
    local control1 = {
        x0 + perpDx * (len * 0.3),  -- 第一个控制点
        y0 + perpDy * (len * 0.3)
    }
    local control2 = {
        x3 + perpDx * (len * 0.3),  -- 第二个控制点
        y3 + perpDy * (len * 0.3)
    }
    
    -- 生成曲线上的点
    local points = {}
    for i = 0, segments do
        local t = i / segments  -- t从0到1
        
        -- 三阶贝塞尔曲线公式
        local mt = 1 - t
        local mt2 = mt * mt
        local mt3 = mt2 * mt
        local t2 = t * t
        local t3 = t2 * t
        
        local x = mt3 * x0 + 
                 3 * mt2 * t * control1[1] + 
                 3 * mt * t2 * control2[1] + 
                 t3 * x3
        
        local y = mt3 * y0 + 
                 3 * mt2 * t * control1[2] + 
                 3 * mt * t2 * control2[2] + 
                 t3 * y3
        local tpos = ccp(math.floor(x * 100 + 0.5) / 100,math.floor(y * 100 + 0.5) / 100)
        table.insert(points,tpos)
    end
    
    -- 供 cc.BezierTo 使用的 config：{ controlPoint_1, controlPoint_2, endPosition }
    local bezierConfig = {
        ccp(control1[1], control1[2]),
        ccp(control2[1], control2[2]),
        ccp(x3, y3)
    }
    return points, bezierConfig
end

-- 通过建筑的等级0id 找到建筑信息 只能找到现在已经建好的
function utils.getBuildInfoByLevel0Id( build_0_id )
    build_0_id = tonumber(build_0_id)
    if not build_0_id then
        return
    end
    local buildId = FunBuildController:call("getMaxLvBuildByType", build_0_id)
    if buildId ~= 0 then
        local buildInfo = FunBuildController:call("getFunbuildForLua", buildId)
        return buildInfo
    end
end

-- 通过建筑的id 找到建筑名称
function utils.getBuildNameById( build_id )
    local act_data = CCCommonUtilsForLua:getPropDictByIdGroup("building", tostring(build_id))
    if act_data and act_data.name then
        return getLang(act_data.name)
    end
end

-- 确保一个结点在一段时间保持某种状态
function utils.ensureNodeState( node, duration, func )
    assert(node,"node is invalid")
    func = func or function() end
    local act_tag = 10713
    node:stopActionByTag(act_tag)
    local act = cc.ActionFloat:create(duration,0,1,function(v) 
        func(node)
    end)
    act:setTag(act_tag)
    node:runAction(act)
end

--深拷贝
function utils.deepCopy( selects )
	-- 深拷贝
	local _res = {}
	local function deepCpy( origin, tbl )
		for k,v in pairs(tbl) do
			if type(v) == 'table' then
				origin[k] = {}
				deepCpy(origin[k], v)
			else
				origin[k] = v
			end
		end
	end
	deepCpy(_res, selects)
	return _res
end

function utils.runOnGLThread( func )
    func = func or function () end
    if not cc.Texture2D:getIsOnPause() then
        func()
        return
    end
    local scene = cc.Director:sharedDirector():getRunningScene()
    scene:runAction(cc.CallFunc:create(func))
end

function utils.getSelfServerId()
    local selfServerId = PlayerInfoController:getSelfServerId()
    if PlayerInfoController:getCrossFightSrcServerId() ~= -1 then
        selfServerId = PlayerInfoController:getCrossFightSrcServerId()
    end
    return selfServerId
end

--创建一个spine动画
--atlasName 动画的atlas文件名
--jsonname 对应的json文件名
function utils.createSpineAnimation(atlasName, jsonName)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. atlasName
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end

--将时间转换为天数
function utils.timeToDays(t)
    return math.ceil(t / Seconds_Per_Day) --86400
end

function utils.getItemNum(itemId)
    itemId = tonumber(itemId)
    if itemId > 0 then
        local tinfo = ToolController:call("getToolInfoForLua", itemId)
        if tinfo ~= nil then
            return tinfo:call("getCNT")
        end
    end
    return 0
end

function utils.getAllVipActiveItems()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local reslists = ToolController:call("getInstance"):getProperty("m_typeTools")
    local reslist = reslists[3]
    local curList = {}
    for i = 1, #reslist do
        local info = ToolController:call("getToolInfoByIdForLua", reslist[i])
        local type2 = info:getProperty("type2")
        if (type2 == 12) then
            local SVIPLevel = playerInfo:getProperty("SVIPLevel")
            if (SVIPLevel > 0) then
                local itemId = info:getProperty("itemId")
                local isSvipTimeId = VipUtil:call("isSvipTimeId", itemId)
                local isVipTimeId = VipUtil:call("isVipTimeId", itemId)
                if (isSvipTimeId or isVipTimeId) then
                    if (info:call("getCNT") > 0) then
                        curList[#curList + 1] = tostring(itemId) 
                    end
                end
            else
                local itemId = info:getProperty("itemId")
                local isVipTimeId = VipUtil:call("isVipTimeId", itemId)
                if (isVipTimeId) then
                    if (info:call("getCNT") > 0) then
                        curList[#curList + 1] = tostring(itemId) 
                    end
                end
            end
        end
    end
    return curList
end

function utils.addTwoPerNum( num1, num2 )
    local showPer = string.find(num1,"%%") and "%" or ""
    num1 = string.gsub(num1,"%%","")
    num2 = string.gsub(num2,"%%","")
    return tostring(atoi(num1) + atoi(num2)) .. showPer
end

function utils.subTwoPerNum( num1, num2 )
    local showPer = string.find(num1,"%%") and "%" or ""
    num1 = string.gsub(num1,"%%","")
    num2 = string.gsub(num2,"%%","")
    return tostring(atoi(num1) - atoi(num2)) .. showPer
end

function utils.isTestServer()
    local isTestServer = false
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType then
        isTestServer = (serverType == ServerType.SERVER_TEST  -- 测试服
                    or serverType == ServerType.SERVER_INNER_TEST 			-- 内网测试服
                    or serverType == ServerType.SERVER_BATTLE_FIELD_TEST 	-- 远古战场测试服
                    or serverType == ServerType.SERVER_DRAGON_BATTLE_TEST 	-- 巨龙战役测试服
                    or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TEST 	-- 巨龙季后赛测试服
                    or serverType == ServerType.SERVER_NEUTRAL_LAND_TEST 	-- 中立地带测试服
                    or serverType == ServerType.SERVER_ARENA_TEST 			-- 竞技场测试服
                    or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL_TEST 	--巨龙战役全球对抗赛服务器
                    or serverType == ServerType.SERVER_DESPOT_TEST 			-- 霸王争夺测试服
                    or serverType == ServerType.SERVER_EMPIRE_TEST          -- 帝王争夺测试服
                    or serverType == ServerType.SERVER_NATIONALWAR_TEST
                    or serverType == ServerType.SERVER_GREEN_TEST
                    or serverType == ServerType.SERVER_WORLD_CRAFT_TEST
                    or serverType == ServerType.SERVER_SEA_WAR_TEST 
                    or serverType == ServerType.SERVER_NIGHT_ARENA_TEST
                    or serverType == ServerType.SERVER_SEA_WAR_KING_TEST
                    or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR_TEST   --巨龙领土战服务器测试
                    or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR_TEST  --巨龙领土战季后赛测试服
                    or serverType == ServerType.SERVER_SKY_BATTLEFIELD_TEST)--天空战场测试			
    end

    return isTestServer
end

function utils.isFunOpenByServer(serverConfig, testServerCofing)
    -- 获取游戏服ID
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local serverId = tonumber(playerInfo:getProperty("selfServerId")) or 0
    -- 获取服务id配置
    local serverConfig = serverConfig
    if utils.isTestServer() then
        serverConfig = testServerCofing
    end

    dump(serverConfig, "serverConfigserverConfig")
    
    local switch = false
    if serverConfig == 'all' then
        switch = true
    else
        -- 判断当前服是否在配置列表里
        local serverList = string.split(serverConfig, ';')
        if serverList then
            for k,v in pairs(serverList) do
                local serverItemList = string.split(v, '-')
                if serverItemList and #serverItemList >= 2 then
                    if serverId >= tonumber(serverItemList[1]) and serverId <= tonumber(serverItemList[2]) then
                        switch = true
                        break
                    end
                else
                    if serverId == tonumber(v) then
                        switch = true
                        break
                    end
                end
            end
        end
    end
    return switch
end

--AniAngle动画方向误差角度
function utils.getAnimDirection(startPos, endPos, AniAngle)
    local getAngleByPos = function(p1,p2)
        local x = p2.x - p1.x
        local y = p2.y - p1.y
        local AngleConst = 180 / math.pi
        return math.atan2(y, x) * AngleConst
    end
    if AniAngle == nil then
        AniAngle = 22.5
    end
    local angle = getAngleByPos(endPos, startPos)
    angle = angle + 360
    angle = angle % 360

    --//行军队列标准角度
    --c++定义：static float Direction_Arr[8] = { 180.0f,135.0f,90.0f,45.0f,0.0f,-45.0f,-90.0f,-135.0f };
    local direction = 0
    if (angle >= 360 - AniAngle and angle <= 360)
        or (angle >= 0 and angle <= AniAngle) then
        direction = 0
    elseif angle > AniAngle and angle <= 90 - AniAngle then
        direction = 1
    elseif angle > 90 - AniAngle and angle <= 90 + AniAngle then
        direction = 2
    elseif angle > 90 + AniAngle and angle <= 180 - AniAngle then
        direction = 3
    elseif angle > 180 - AniAngle and angle <= 180 + AniAngle then
        direction = 4
    elseif angle > 180 + AniAngle and angle <= 270 - AniAngle then
        direction = 5
    elseif angle > 270 - AniAngle and angle <= 270 + AniAngle then
        direction = 6
    elseif angle > 270 + AniAngle and angle <= 360 - AniAngle then
        direction = 7
    end

    return direction
end

function utils.getTime()
    return WorldController:call("getInstance"):call("getTime")
end

function utils.resetSpriteFrame(spr, changeName, defalutName)
    local picFrame = utils.getSafeSpriteFrame( changeName, defalutName or "blankFrame.png" )
    if picFrame then
        spr:setSpriteFrame(picFrame)
    end
end

function utils.formatBgSprite(spr)
	local screenSize = cc.Director:getInstance():getWinSize()
	local bgWidth = spr:getContentSize().width
    spr:setScale(screenSize.width / bgWidth)
end

function utils.foramtInstantTime(t)
    return os.date("%Y-%m-%d %H:%M:%S",t)
end

function utils.tryReqMuiltReward(ids)
	if not ids then
		return
	end
	if type(ids) == "string" then
		ids = {ids}
	end
	local ids_ = {}
	for _,v in ipairs(ids) do
		if v ~= "" then
			table.insertUnique(ids_,v)
		end
	end
	local rewardIdList = {}
	for _,id in ipairs(ids_) do
		local rwd = GlobalData:call("getCachedRewardData", id)
		local rwdData = arrayToLuaTable(rwd)
		if #rwdData == 0 then 
            table.insert(rewardIdList, id)
        end
	end
	if #rewardIdList > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardIdList)
    end
end

function utils.getTableViewMaxOffset(tab)
    if not tab then
        return 0
    end
    local contentSize = tab:getContentSize()
    local viewSize = tab:getViewSize()
    local maxOffset = viewSize.height - contentSize.height
    return maxOffset
end

--- 根据 colorKeyMap 中的键取 RGB，生成 cc.c3b（key 会转为大写再查表）
--- @param key string 如 "B69E77"
--- @return userdata|nil cc.c3b，未配置时返回 nil
function utils.c3bFromColorKey(key)
    if key == nil or key == "" then
        return nil
    end
    local rgb = utils.colorKeyMap[string.upper(tostring(key))]
    if not rgb or type(rgb) ~= "table" then
        return nil
    end
    return cc.c3b(rgb[1], rgb[2], rgb[3])
end

--- 根据 colorKeyMap 中的键与透明度生成 cc.c4b；alpha 为 0~255（与 Cocos cc.c4b 一致）
--- @param key string 如 "B69E77"
--- @param alpha number 0~255
--- @return userdata|nil cc.c4b，未配置时返回 nil
function utils.c4bFromColorKey(key, alpha)
    if key == nil or key == "" then
        return nil
    end
    local rgb = utils.colorKeyMap[string.upper(tostring(key))]
    if not rgb or type(rgb) ~= "table" then
        return nil
    end
    local a = tonumber(alpha) or 255
    if a < 0 then
        a = 0
    elseif a > 255 then
        a = 255
    end
    return cc.c4b(rgb[1], rgb[2], rgb[3], a)
end


-- 获取开服x天后零点时间戳
function utils.getOpenServerDaysZeroTimestamp(day)
    local serverOpenTime = GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    -- 先取开服当天零点，再加N天
    local openServerMidnight = serverOpenTime - (serverOpenTime % 86400)
    return openServerMidnight + (day or 0) * 86400
end

-- 获取当前是开服第几天（开服当天为第1天）
function utils.getCurrentOpenServerDay()
    local serverOpenTime = GlobalData:call("shared"):getProperty("serverOpenTimeForUser")
    local openServerMidnight = serverOpenTime - (serverOpenTime % 86400)
    local now = getTimeStamp()
    local currentMidnight = now - (now % 86400)
    return math.floor((currentMidnight - openServerMidnight) / 86400) + 1
end

function utils.loadDynamicResourceByFoldName(foldName)
    if foldName == nil or foldName == "" then
        return false
    end

    local configKey = foldName .. "_frames"
    local framesStr = CCCommonUtilsForLua:getPropByIdGroup("data_config", configKey, "k1")
    if not string.isNilOrEmpty(framesStr) then
        local tv = string.split(framesStr, "|")
        for _, v in ipairs(tv) do
            CCLoadSprite:call("loadDynamicResourceByName", v)
        end
        return true
    end

    for i = 1, 100 do
        local name = foldName .. "_" .. i
        if not CCLoadSprite:call("loadDynamicResourceByName", name) then
            break
        end
    end
    return true
end

--[[
    创建单个道具图标节点（icon_kuang + iconNode + frame_03 + numLabel + BG_zhuangbeiwaikuang + 可选已领取蒙层）
    itemData : 必填，道具数据（传给 LibaoCommonFunc.createRewardItemInfo）
    iconSize : 道具图标尺寸，默认 60（borderScale 自动按 iconSize/100 计算）
    fontSize : 数量标签字号，默认 15
    gotIcon  : 已领取勾选图标名，如 "ICON_duihao.png" 或 "Common666_green_yes.png"，传 nil 则不加蒙层
    返回: baseNode
]]
function utils.createRewardItemNode(itemData, iconSize, fontSize, gotIcon)
    local iconCellWidth = iconSize or 60
    fontSize = fontSize or 15
    local borderScale = iconCellWidth / 100

    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)

    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(nodeSize.width / 2, nodeSize.height / 2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)

    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(nodeSize.width / 2, nodeSize.height / 2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)

    local bg = CCLoadSprite:call("createScale9Sprite", "frame_03.png")
    bg:setAnchorPoint(cc.p(0, 0))
    bg:setContentSize(cc.size(176, 22))
    local scale = iconCellWidth / bg:getContentSize().width
    bg:setScaleX(-scale)
    bg:setPosition(cc.p(nodeSize.width, 0))
    baseNode:addChild(bg)

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", fontSize, cc.size(0.0, 0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(nodeSize.width - 5, 2))
    numLabel:setAnchorPoint(cc.p(1, 0))
    numLabel:setTag(4)
    baseNode:addChild(numLabel)

    LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, iconCellWidth, nil, numLabel, nil, true)

    local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
    headBG2:setScale(borderScale)
    headBG2:setPosition(cc.p(nodeSize.width / 2, nodeSize.height / 2))
    baseNode:addChild(headBG2)

    if gotIcon then
        local spDuigou = CCLoadSprite:createSprite(gotIcon)
        baseNode:addChild(spDuigou)
        spDuigou:setPosition(iconCellWidth / 2, iconCellWidth / 2)
        local color = cc.LayerColor:create()
        color:setOpacity(100)
        color:setColor(cc.c3b(0, 0, 0))
        color:setContentSize(cc.size(iconCellWidth, iconCellWidth))
        baseNode:addChild(color)
    end

    return baseNode
end
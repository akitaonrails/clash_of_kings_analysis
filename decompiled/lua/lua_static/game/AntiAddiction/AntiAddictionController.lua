----------------------------
-- Author: zhangtao
-- Date: 2019-12-06
-- 实名认证控制类
----------------------------
local AntiAddictionController = class("AntiAddictionController")

local identifyType_None = 0
local identifyType_NeedRegist = 1
local identifyType_HasRegist = 2

local identifyAgeType_None = 0
local identifyAgeType_1 = 1
local identifyAgeType_2 = 2
local identifyAgeType_3 = 3

-- identifyinfo.data
-- 客户段发送无
-- 服务器下发字段
-- identifyType 认真类型:0 无需认证。 1、未认证。 2、已认证
-- onlineTime 在线时长。
-- ageType 0 无需判断。1、阶段1（0-8） 2、阶段2（8-16） 3、阶段3（16-18）
-- onePayLimit 单次付费限制。
-- monthPayLimit 月付费限制。
-- curMonthPayCount 当前月付费额。

-- identifyinfo.regist
-- 客户段发送字段
-- name  姓名
-- identifyCard 身份证号
-- 服务器发送同上
local getIdentifyInfoCmd = class("getIdentifyInfoCmd", LuaCommandBase)
function getIdentifyInfoCmd.create(callBack)
    local ret = getIdentifyInfoCmd.new()
    ret:initWithName("identifyinfo.data")
    ret._callBack = callBack
    -- dump(" getIdentifyInfoCmd.create() ~~~~~~~~~~")
    return ret
end

function getIdentifyInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

--[[
    协议 identifyinfo.reporting
    参数    birthday （long）
    activedate（long）
    pi（String） 注册不需要，获取信息需要
    
    返参
    ageType
    onePayLimit
    monthPayLimit
    curMonthPayCount
    underAgePlaytime
--]]

local getIdentifyInfoReporting = class("getIdentifyInfoReporting", LuaCommandBase)

function getIdentifyInfoReporting.create(birthday, activedate, pi, callBack)
    local ret = getIdentifyInfoReporting.new()     ret:initWithName("identifyinfo.reporting")
    ret._callBack = callBack
    ret:putParam("birthday", CCString:create(birthday))
    ret:putParam("activedate", CCString:create(activedate))
    ret:putParam("pi", CCString:create(pi))

    return ret
end

function getIdentifyInfoReporting:handleReceive(dict) 
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

local registUserCmd = class("registUserCmd", LuaCommandBase)
function registUserCmd.create(name, identifyCard, callBack)
    local ret = registUserCmd.new()
    ret:initWithName("identifyinfo.regist")
    ret._callBack = callBack
    ret:putParam("name", CCString:create(name))
    ret:putParam("identifyCard", CCString:create(identifyCard))
    return ret
end

function registUserCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= self.name then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		return true
    end
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "registUserCmd  regist.handleReceive() ~~~~~~~~~~")

    if self._callBack then
        self._callBack(tbl)
    end

    return true
end

function AntiAddictionController:ctor()
    self.m_curCountTime = 0
    self.m_onlineTime = 0
    -- 0:无续判断的。1:0-8岁，禁止支付。2:8-16岁，少量支付 3:16-18少量支付2
    self.m_userAgeType = identifyAgeType_None
    self.m_curMonthPayCount = 0
    self.m_monthPayLimit = 0
    self.m_onePayLimit = 0
    self.curView = nil
    self.curViewName = nil
    self.m_guestPlayTime = 0
    -- 0无需认证，1为未认证，2为已认证
    self.identifyType = identifyType_None
    -- self:setRegistData()
    -- 已经收到实名认证的推送
    self.isAlreadyReceivedPushMsg = false;

end

function AntiAddictionController:purge()
    if self.curView then
        self.curView:removeFromParent()
        self.curView = nil
    end
    self.m_curCountTime = 0
    self.m_onlineTime = 0
    self.m_userAgeType = identifyAgeType_None
    self.m_curMonthPayCount = 0
    self.m_monthPayLimit = 0
    self.m_onePayLimit = 0
    self.curViewName = nil
    self.identifyType = identifyType_None
end

function AntiAddictionController:updateFireEvent(key, dict)
    if key == "checkState" then
        self:checkState()
    -- else key == "getRegistState" then
    --     dict.setObject()
    elseif key == "showAntiTimeView" then
        if self.identifyType == identifyType_HasRegist and self.m_userAgeType ~= identifyAgeType_None then
            local leftTime = self:getLeftPlayTime()
            if leftTime > 0 then
                YesNoDialog2(getLang("107527"), "", nil, {
                beUpdate = true,
                contentEndTime = leftTime,
                contentWithTime = "52228083",
                oneBtnOK = true,
                })
            end
        end
    elseif key == "getAutiTime" then
        if dict then
            local leftTime = self:getLeftPlayTime()
            dict:setObject(CCString:create(leftTime), "leftTime")
        end
    end

end

-- 取实名数据
function AntiAddictionController:getIdentifyInfo()

    local function callback(data)
        self:getIdentifyInfoBack(data)
    end

    if not CCCommonUtilsForLua:isFunOpenByKey("anti_addiction") then
        self.isAlreadyReceivedPushMsg = true
        return
    end

    if CCCommonUtilsForLua:isFunOpenByKey("anti_addiction_http") then
        if self:checkNeedIdentitfy() then
            self:getIdentifyInfoOnHttp(callback)
        end
        self.isAlreadyReceivedPushMsg = true
        return
    end

    

    local cmd =  getIdentifyInfoCmd.create(callback)
    cmd:send()
end

-- 查看是否需要认证
-- 1、跨服不认证 
-- 2、某些渠道不需要实名认证 根据配置来 
-- 3、注册国家 是CN 并且 用户国家也是CN 需要认证 
-- 4、注册国家 是HK 并且 用户国家也是HK 需要认证 
-- 5、注册国家 是MO 并且 用户国家也是MO 需要认证  
-- 6、GM 1不用认证 
-- 7、内网登录不认证

function AntiAddictionController:checkNeedIdentitfy()

    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_TEST  -- 测试服
    or serverType == ServerType.SERVER_INNER_TEST then -- 内网测试服
        return false
    end

    local analyticID = GlobalData:call("shared"):getProperty("analyticID")
    local analyticIDs = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "anti_addiction_analytics", "k1");
    if string.find(analyticIDs .. "|", analyticID .. "|") then
        return false;
    end

    local isCatappult = cc.FileUtils:getInstance():isFileExist(CATAPPULT_PLATFORM_CONFIG_FILE)
    if isCatappult then
        return false;
    end

    local _regCountry = ""
    local _ipCountry = ""
    if PlayerInfoController then
        local cross = PlayerInfoController:getCrossFightSrcServerId()
        if cross and cross ~= - 1 then
            return false
        end
        _regCountry = PlayerInfoController:getRegCountry()
        _ipCountry = PlayerInfoController.ipCountry 
        if _ipCountry == null or _ipCountry == "" then
            _ipCountry = _regCountry
        end
    end


    local _isOpen = (_regCountry == "CN" and _ipCountry == "CN" );

    if CCCommonUtilsForLua:isFunOpenByKey("anti_addiction_http_hk_mo") then
        _isOpen = ( 
            ( _regCountry == "CN" and _ipCountry == "CN" ) or 
            ( _regCountry == "MO" and _ipCountry == "MO" ) or 
            ( _regCountry == "HK" and _ipCountry == "HK" )
            );
    end

    if not _isOpen then
        return false
    end

    if PlayerInfoController then
        local gmFlag = PlayerInfoController:getGmFlag()
        if gmFlag == 1 then
            return false
        end
    end
    
    return true
end

--2.查询是否实名制
function AntiAddictionController:getIdentifyInfoOnHttp(callBack)

    local _url = "https://accountapi1.elexapp.com/services/v2/realname/checkantiaddiction/10001001"
    local _tag = "get_addiction_info"
    local _curTime = getTimeStamp()    
    local _deviceId = CCCommonUtilsForLua:call("getDeviceUid")
    local uid = PlayerInfoController and PlayerInfoController:getUid() or ""
    local _postStr = string.format("deviceId=%s&time=%s&uid=%s&key=Xbr6jXQe7EQE8mYe",_deviceId, _curTime, uid)
    local _sig = c_calculateMd5(_postStr)  
    local _postData =
    {   ["deviceId"] = _deviceId,
        ["time"] = _curTime,
        ["uid"] = uid,
        ["sig"] = _sig
    }
    local _json = require("CommonLib.dkjson")
    local _postJson = _json.encode(_postData)

    local function _func(JsonStr)
        if JsonStr then
            local _responseData = _json.decode(JsonStr)  
            local data = {}        
            if _responseData.code == 0 then
                self.isAlreadyReceivedPushMsg = true
                if _responseData.body then
                    
                    if _responseData.body.status == "1" then -- 已认证
                        local function callback(data)
                            data.identifyType = identifyType_HasRegist
                            if callBack then
                                callBack(data)
                            end                            
                        end

                        local cmd = getIdentifyInfoReporting.create(
                            _responseData.body.birthday,
                            _responseData.body.activedate,
                            _responseData.body.pi,
                            callback)
                        cmd:send()

                    else  -- 未实名认证
                        local _data = {}
                        _data.identifyType = identifyType_NeedRegist
                        if callBack then
                            callBack(_data)
                        end
                    end
                    return 
                end
            end
        end
    end

    local _handler = luaRegisterHandler(_func)

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(_url), "url")
    dict:setObject(CCString:create(_tag), "tag")
    dict:setObject(CCString:create(_postJson), "postData")
    dict:setObject(CCString:create("Content-Type: application/json; charset=utf-8"), "header")
    dict:setObject(CCInteger:create(1), "requestType")
    dict:setObject(CCInteger:create(_handler), "luaFunc")    
    CCCommonUtilsForLua:call("httpRequest", dict)
end

-- 实名认证的推送。
function AntiAddictionController:onPushAddictionData(data)
    self.isAlreadyReceivedPushMsg = true
    self:getIdentifyInfoBack(data)
end

-- onData_init_end 消息后 还没有收到实名认证的推送 那就再请求一下。
function AntiAddictionController:onAntiPushMsgCheck()
    if self.isAlreadyReceivedPushMsg == false then
        self:getIdentifyInfo()
    end
end

function AntiAddictionController:getIdentifyInfoBack(data)
    self:setRegistData(data)
    CCSafeNotificationCenter:call("postNotification", "anti.addiction.update")
    self:checkState()

    if self.identifyType == identifyType_HasRegist  then
        -- 已认证，判断年龄段游戏时间
        if self.m_userAgeType == identifyAgeType_None  then
            return
        end
        local leftTime = self:getLeftPlayTime()
        if leftTime > 0 then
            YesNoDialog2(getLang("107527"), "", nil, {
            beUpdate = true,
            contentEndTime = leftTime,
            contentWithTime = "52228083",
            oneBtnOK = true,
            })
        end
    end
    
end

-- 防沉迷系统的检查判断都在这
function AntiAddictionController:checkState()
    if SceneController:call("getCurrentSceneId") == SCENE_ID_LOADING then
        -- return
        local test=""
    end
    if self.identifyType == identifyType_NeedRegist then
        -- 未认证,需要弹提示
        self:showAasTipsWithGuest()
        return 
    elseif self.identifyType == identifyType_HasRegist then
        -- 已认证，判断年龄段游戏时间
        self:checkAntiTime()
        return 
    end
    return 
end

function AntiAddictionController:initData(userDict)
    self.m_curCountTime = 0
    self.m_onlineTime = 0
    self.m_userAgeType = 0
    self.m_curMonthPayCount = 0
    local onlineTime = userDict:objectForKey("onlineTime")
    if onlineTime then 
        self.m_onlineTime = onlineTime:intValue() / 1000
        self.m_onlineTime = 0
        -- 获取在线时间时的系统时间
        self.m_curCountTime = getTimeStamp()
    end

    local userAge = userDict:objectForKey("userAge")
    if userAge then 
        self.m_userAgeType = userAge:intValue()
    end

    local monthPayCount = userDict:objectForKey("monthPayCount")
    if monthPayCount then 
        self.m_curMonthPayCount = monthPayCount:intValue()
    end
    self.identifyType = 0
    -- self:setRegistData()
    -- dump(self, "AntiAddictionController:initData self is:")
end

function AntiAddictionController:showAasTipsWithGuest()
    -- dump(self.curViewName, "AntiAddictionController:showAasTipsWithGuest self.curViewName is: ")
    if self.curViewName then
        return
    end
    local showGuest = false  -- 关闭 游客模式
    local time = getTimeStamp()
    local endTime = self:getGuestEndTime()
    -- dump(endTime, "AntiAddictionController:initData endTime is:")
    if time > endTime then
        -- 在线时长超过限制时间
        showGuest = false
    else
        local function callBack()
            self:checkState()
        end
        DataController.TimeEventController:addTimeListener({
            key = "antiAddictionSystem",
            time = endTime,
            _callBack = callBack,
        })
    end
    self.curViewName = true
    self.curView = Drequire("game.AntiAddiction.AntiAddictionRegisterView").create({ showGuest = showGuest, guestEndTime = endTime })
end

function AntiAddictionController:setShowViewState(viewName)
    -- dump(viewName, "setShowViewState")
    self.curViewName = viewName
    self.curView = nil
end

function AntiAddictionController:setGuestState()
    self.identifyType = identifyType_NeedRegist
end

function AntiAddictionController:startRegist(userName, userNum)
    -- TODO 发送消息
    local function _callBack(data)
        if data.errorCode and data.errorCode ~= "" then
            LuaController:flyHint("", "", getLang("41599004"))
            CCSafeNotificationCenter:call("postNotification", "identifyinfo.regist.back")
        else
            self:setRegistData(data)
            if self.curView then
                self.curView:removeFromParent()
                self:setShowViewState(nil)
            end
            --LuaController:flyHint("", "", getLang("41599003"))
            -- 注册成功 改为 提示框。            
            local content = ""
            if self.m_userAgeType == identifyAgeType_1 then
                content = "52228086"
            elseif self.m_userAgeType == identifyAgeType_2 then
                content = "52228087"
            elseif self.m_userAgeType == identifyAgeType_3 then
                content = "52228088"
            else
                content = "52228089"
            end

            local countryName = PlayerInfoController:getRegCountry()
            if countryName == "MO" or countryName == "HK" then
                content = "41599024" 
            end
            
            Drequire("game.AntiAddiction.AntiAddictionTipsView").create({
                oneBtn = true, content = getLang(content)
            })

            self:checkAntiTime()
            CCSafeNotificationCenter:call("postNotification", "anti.addiction.update")
        end
    end

    if CCCommonUtilsForLua:isFunOpenByKey("anti_addiction_http") then
        self:startRegistHttps(userName, userNum, _callBack)
        return
    end

    local cmd = registUserCmd.create(userName, userNum, _callBack)
    cmd:send()    
end


function AntiAddictionController:startRegistHttps(userName, userNum, callBack)
    local _url = "https://accountapi1.elexapp.com/services/v2/realname/addantiaddiction/10001001"
    local _tag = "register_addiction"
    local _curTime = getTimeStamp()    
    local _deviceId = CCCommonUtilsForLua:call("getDeviceUid")
    local uid = PlayerInfoController and PlayerInfoController:getUid() or ""
    local _encodedTag = "0"
    local _idnumber = userNum
    local _userName = userName
    local _type = 0
    local _regCountry = ""
    if PlayerInfoController then
        _regCountry = PlayerInfoController:getRegCountry()
    end
    if _regCountry == "MO" or _regCountry == "HK" then
        _type = 1
    end

    local _postStr = string.format("deviceId=%s&encodedTag=%s&idnumber=%s&realname=%s&time=%s&type=%s&uid=%s&key=Xbr6jXQe7EQE8mYe",
    _deviceId, _encodedTag, _idnumber, _userName, _curTime, _type, uid)
    local _md5 = require("CommonLib.md5")
    local _sig = c_calculateMd5(_postStr)  
   
    local _postData =
    {   ["deviceId"] = _deviceId,
        ["encodedTag"] = _encodedTag,
        ["idnumber"] = _idnumber,
        ["realname"] = _userName,        
        ["time"] = _curTime,
        ["type"] = _type,
        ["uid"] = uid,
        ["sig"] = _sig
    }
    
    local _json = require("CommonLib.dkjson")
    local _postJson = _json.encode(_postData)

    local function _func(JsonStr)
        if JsonStr then
            local _responseData = _json.decode(JsonStr)  
            local _data = self:setHttpRegisterData(_responseData)
            if _data.errorCode then
                LuaController:flyHint("", "", getLang("41599004"))
                CCSafeNotificationCenter:call("postNotification", "identifyinfo.regist.back")
            else
                self:getIdentifyInfoOnHttp(callBack)    
            end
            
        end
    end

    local _handler = luaRegisterHandler(_func)

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(_url), "url")
    dict:setObject(CCString:create(_tag), "tag")
    dict:setObject(CCString:create(_postJson), "postData")
    dict:setObject(CCString:create("Content-Type: application/json; charset=utf-8"), "header")
    dict:setObject(CCInteger:create(1), "requestType")
    dict:setObject(CCInteger:create(_handler), "luaFunc")    
    CCCommonUtilsForLua:call("httpRequest", dict)

end

function AntiAddictionController:setHttpRegisterData(_responseData)
    local _data = {}
    _data.identifyType = identifyType_None
    _data.ageType = identifyAgeType_None

    if _responseData.code == 0 or _responseData.code == 105405 then --注册成功
        _data.identifyType = identifyType_HasRegist
        return _data
    end

    if _responseData.code == 105405 then --已认证过:
        _data.identifyType = identifyType_HasRegist
        return _data
    end

    if _responseData.code == 105401 or _responseData.code == 105402 or _responseData.code == 105403 or _responseData.code == 105404 then --已认证过:
        _data.identifyType = identifyType_NeedRegist
        _data.errorCode = _responseData.code 
        return _data
    end

    _data.identifyType = identifyType_NeedRegist
    _data.errorCode = _responseData.code 
    return _data
end

function AntiAddictionController:setRegistData(data)
    -- dump(data, "AntiAddictionController:setRegistData data is: ")
    if data == nil then
        data = {}
    end
    self.identifyType = tonumber(data.identifyType) or identifyType_None
    CCUserDefault:sharedUserDefault():setIntegerForKey("identifyType", self.identifyType)

    self.m_userAgeType = tonumber(data.ageType) or identifyAgeType_None
    self.m_curMonthPayCount = tonumber(data.curMonthPayCount) or 0
    self.m_monthPayLimit = tonumber(data.monthPayLimit) or 0
    self.m_onePayLimit = tonumber(data.onePayLimit) or 0
    self.m_underAgePlaytime = tonumber(data.underAgePlaytime) or -1
    if self.m_underAgePlaytime > 0 then
        self.m_underAgePlaytime = self.m_underAgePlaytime / 1000
        self.m_underAgePlaytime = getTimeStamp() + self.m_underAgePlaytime 
    end
    CCUserDefault:sharedUserDefault():setIntegerForKey("userAgeType", self.m_userAgeType)
    if data.onlineTime then
        self.m_onlineTime = (tonumber(data.onlineTime) or 0) / 1000
        -- 获取在线时间时的系统时间
        self.m_curCountTime = getTimeStamp()
    end


    -- 反向开关
    if not CCCommonUtilsForLua:isFunOpenByKey("AntiAddictionEighteenTips_no") then
        
        if self.identifyType == identifyType_HasRegist and self.m_userAgeType ~= identifyAgeType_None then
            ---- zhaibin  --- 之前是 倒计时提示  -- 新规 又服务器给倒计时
            if true then
                return 
            end

            local endTime = self:getLeftPlayTime()
            local curTime = getTimeStamp()
            local function callBack()
                YesNoDialog2(getLang("107527"), "", nil, {
                    beUpdate = true,
                    contentEndTime = self:getLeftPlayTime(),
                    contentWithTime = "52228083",
                    oneBtnOK = true,
                    })
            end

            if fales then--endTime - 300 > curTime then
                -- 提示5分钟后即将到达沉迷效果
                DataController.TimeEventController:addTimeListener({
                    key = "antiAddictionSystemTipFiveMinutes",
                    time = endTime - 300,
                    _callBack = callBack,
                })
            end

            if endTime - 600 > curTime then
                -- 提示10分钟后即将到达沉迷效果
                DataController.TimeEventController:addTimeListener({
                    key = "antiAddictionSystemTipTenMinutes",
                    time = endTime - 600,
                    _callBack = callBack,
                })
            end
        end
    end

    -- 试玩时间统计。
    if self.identifyType == identifyType_NeedRegist then
        self.m_guestStartTime = CCUserDefault:sharedUserDefault():getIntegerForKey("identifyPlayTime", 0)
        self.m_guestPlayTime = self.m_guestStartTime

        local function callBack()
            local curTime = getTimeStamp()
            self.m_guestPlayTime = self.m_guestStartTime + getTimeStamp() - self.m_curCountTime
            CCUserDefault:sharedUserDefault():setIntegerForKey("identifyPlayTime", self.m_guestPlayTime)
            CCUserDefault:sharedUserDefault():flush()
        end

        DataController.TimeEventController:addTimeListener({
            key = "antiAddictionSystemGuestTimeCount",
            offTime = 1,
            _callBack = callBack,
            beRepeat = 1,
        })
        self.m_guestTimeSign = true
    else
        if self.m_guestTimeSign then
            DataController.TimeEventController:removeTimeListener("antiAddictionSystemGuestTimeCount")
            self.m_guestTimeSign = nil
        end
    end
end

function AntiAddictionController:getGuestEndTime()
    local endTime = 0 -- self.m_curCountTime + 3600 - self.m_guestStartTime    -- zhaibin 没有试玩时间
    return endTime
end

-- 检测可游戏的时间段，包含夜间(北京时间晚10点至8点，即系统时间14点至24点)无法游戏，在线时长不超过3小时
function AntiAddictionController:checkAntiTime()
    if self.m_userAgeType == identifyAgeType_None then
        return
    end

   -- 防沉迷系统 2021年8月31日 国家新规定

    local function exitGame()
        GameController:call("quitGame")
    end
    -- 5，6，7  （20，21一小时可以玩） 其他劝退
    local leftTime = self:getLeftPlayTime()
    
    if leftTime > 0 then
        local function callBack()
            if not self.m_curTipView then
                self.m_curTipView = Drequire("game.AntiAddiction.AntiAddictionTipsView").create({
                    oneBtn = true, 
                    content = getLang("52228084", 0), 
                    _callBack = exitGame,
                })
            end
        end
        DataController.TimeEventController:addTimeListener({
            key = "antiAddictionSystemTimeNotify",
            time = leftTime,
            _callBack = callBack,
        })
    else
         -- 其他时间劝退
         if not self.m_curTipView then
            self.m_curTipView = Drequire("game.AntiAddiction.AntiAddictionTipsView").create({
                oneBtn = true, 
                content = getLang("52228085"), 
                _callBack = exitGame,
            })
         end
    end

    if true then
        return
    end
    
------ end--------------
    
    -- 取系统时间明日
    local dayEndTime = GlobalDataCtr.getTomorrowTime() - 36000
    local curTime = getTimeStamp()
    local lastEndTime = 0
    if dayEndTime <= curTime then
        local function endGame()
            GameController:call("quitGame")
        end
        -- 游戏进入夜间模式
        self.curView = Drequire("game.AntiAddiction.AntiAddictionTipsView").create({
            oneBtn = true, 
            content = getLang("52228085"), 
            _callBack = endGame,
        })
        return
    else
        lastEndTime = dayEndTime
    end

    local playGameEndTime = self.m_curCountTime - self.m_onlineTime + 3600 * 1.5
    if playGameEndTime <= curTime then
        local function endGame()
            GameController:call("quitGame")
        end
        -- 游戏时长达到1.5小时
        self.curView = Drequire("game.AntiAddiction.AntiAddictionTipsView").create({
            oneBtn = true, content = getLang("52228084", 0), _callBack = endGame,
        })
        return
    else
        if lastEndTime > playGameEndTime then
            lastEndTime = playGameEndTime
        end
    end

    if lastEndTime > 0 then
        local function callBack()
            self:checkState()
        end
        DataController.TimeEventController:addTimeListener({
            key = "antiAddictionSystemTimeNotify",
            time = lastEndTime,
            _callBack = callBack,
        })
    end
end

local defaultProductToPrice = {
    ["gold_1"] = 30,
    ["gold_2"] = 68,
    ["gold_3"] = 128,
    ["gold_4"] = 328,
    ["gold_5"] = 648,
    ["gold_6"] = 163,
    ["gold_8"] = 6,
}
function AntiAddictionController:checkPayState(dollar, product_id)
    if self.identifyType == identifyType_None
        or (self.identifyType == identifyType_HasRegist and self.m_userAgeType == identifyAgeType_None)
        then
        return true
    end

    if self.identifyType == identifyType_NeedRegist then
        -- 未认证无法付费
        YesNoDialog:call("show", getLang("41599015"))
        return false
    elseif self.identifyType == identifyType_HasRegist then
        -- 已认证未达标
        if self.m_userAgeType == identifyAgeType_1 then
            YesNoDialog:call("show", getLang("52228090"))
            return false
        else
            local price
            local payStr = LuaController:call("getDollarString", dollar, product_id)
            local pos = string.find(payStr, "RMB")
            if pos ~= nil then
                price = tonumber(string.gsub(payStr, "[^ 0-9]", ""))
            end
            if price == nil  then
                price = defaultProductToPrice[product_id]
            end
            if price == nil then
                return true
            end
            if price + self.m_curMonthPayCount > self.m_monthPayLimit
                or price > self.m_onePayLimit
                then
                if self.m_userAgeType == identifyAgeType_2 then
                    YesNoDialog:call("show", getLang("52228091",price, self.m_curMonthPayCount))
                else
                    YesNoDialog:call("show", getLang("52228092",price, self.m_curMonthPayCount))
                end
                return false
            end
        end
    end
    return true
end
local defaultCostToPrice = {
    ["4.99"] = 30,
    ["9.99"] = 68,
    ["19.99"] = 128,
    ["49.99"] = 328,
    ["99.99"] = 648,
    ["14.99"] = 163,
    ["0.99"] = 6,
}
function AntiAddictionController:SynchronizePayCost(data)
    local price = tonumber(defaultCostToPrice[data.cost]) or 0
    self.m_curMonthPayCount = self.m_curMonthPayCount + price
end

-- function AntiAddictionController:getLeftPlayTime()
--     local dayEndTime = GlobalDataCtr.getTomorrowTime() - 36000
--     local curTime = getTimeStamp()
--     local lastEndTime = 0
--     if dayEndTime <= curTime then
--         -- 已经过时间了
--         return -1
--     else
--         lastEndTime = dayEndTime
--     end

--     local playGameEndTime = self.m_curCountTime - self.m_onlineTime + 3600 * 1.5
--     if playGameEndTime <= curTime then
--         return -1
--     else
--         if lastEndTime > playGameEndTime then
--             lastEndTime = playGameEndTime
--         end
--     end

--     if lastEndTime > 0 then
--         local function callBack()
--             self:checkState()
--         end
--         DataController.TimeEventController:addTimeListener({
--             key = "antiAddictionSystemTimeNotify",
--             time = lastEndTime,
--             _callBack = callBack,
--         })
--     end

--     return lastEndTime
-- end


-- [[防沉迷系统 2021年8月31日 国家新规定 只能在 5，6，7 20 -21 一个小时
function AntiAddictionController:getLeftPlayTime()
    if self.m_underAgePlaytime >= 0 then    
        if self.m_underAgePlaytime == 0 then
           return 0 
        end
        return self.m_underAgePlaytime
    end
    local leftTime = 0
    local mark = os.date("!%w;%H;%S")
    local solts = splitString(mark, ";")
    if solts[1] == "0" or solts[1] == "5" or solts[1] == "6" then       
        local mark = os.date("%X")
        local times = splitString(mark, ":")
        if times[1] == "20" then
            local offTime =  3600 -  tonumber(times[2]) * 60 - tonumber(times[3])
            leftTime =  getTimeStamp() + offTime
       end
    end

    return leftTime
end

function AntiAddictionController:OnPushAddictionUserOff(tab)
    local function exitGame()
        GameController:call("quitGame")
    end
    if not self.m_curTipView then
        self.m_curTipView = Drequire("game.AntiAddiction.AntiAddictionTipsView").create({
            oneBtn = true, 
            content = getLang(tab["errorCode"] or "52228085"), 
            _callBack = exitGame,
        })
    end
   
end

return AntiAddictionController
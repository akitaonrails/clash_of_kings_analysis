-- 错误捕获模块

CatchErrorController = class("CatchErrorController")
local _url = "http://p1cok.elexapp.com/gameservice/clienterror.php";
-- local _url = "http://localhost:3000";


local s_instance = nil
function CatchErrorController.getInstance()
    if not s_instance then
        s_instance = CatchErrorController.new()
    end

    return s_instance
end

-- cc.Application:getInstance():getTargetPlatform()各个值对应平台
-- WINDOWS      = 0,
-- LINUX        = 1,
-- MAC          = 2,
-- ANDROID      = 3,
-- IPHONE       = 4,
-- IPAD         = 5,
-- BLACKBERRY   = 6,
-- NACL         = 7,
-- EMSCRIPTEN   = 8,
-- TIZEN        = 9,
-- WINRT        = 10,
-- WP8          = 11,

function CatchErrorController:postError(errMsg)
    -- local function _func(resp)
    --     if resp then
    --         dump(resp)
    --     end
    -- end

    -- local _handler = luaRegisterHandler(_func)
    
    local uid = PlayerInfoController:getUid()
    local regCountry = PlayerInfoController:getRegCountry()
    local serverType = PlayerInfoController:getServerType()
    local sserverId = PlayerInfoController:getSelfServerId()
    local cserverId = PlayerInfoController:getCurrentServerId()
    local pf = cc.Application:getInstance():getTargetPlatform()
    local version = GlobalData:call("shared"):getProperty("version")
    local xmlVersion =  GlobalData:call("shared"):getProperty("xmlVersion")
    local usingXmlVersion = GlobalData:call("shared"):getProperty("usingXmlVersion")
    local serverVersion = GlobalData:call("shared"):getProperty("serverVersion")
    local serverXmlVersion = GlobalData:call("shared"):getProperty("version")

    local postData = string.join("", "uid=", uid, "&regCountry=", regCountry,  "&serverType=", serverType,
                 "&selfServerId=", sserverId, "&curServerId=", cserverId, "&pf=", pf, "&version=" , version,
                 "&xmlVersion=", xmlVersion, "&usingXmlVersion=", usingXmlVersion, "&serverVersion=", serverVersion,
                 "&serverXmlVersion=", serverXmlVersion, "&errMsg=", errMsg  )

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(_url), "url")
    dict:setObject(CCInteger:create(1), "requestType")
    dict:setObject(CCString:create(postData), "postData")
    -- dict:setObject(CCInteger:create(_handler), "luaFunc")
    CCCommonUtilsForLua:call("httpRequest", dict)
end

function CatchErrorController:postHostpitalEffect(total)
    local strUp = ""
    local tbl = {
        uid = utils.getSelfUid(),
        time = os.date("!%Y-%m-%d %H:%M:%S",getWorldTime())
    }
    local imperialInfo = GlobalData:call("shared"):getProperty("imperialInfo")
    for k, v in pairs (imperialInfo) do
        local buildId = math.floor(k / 1000)
        if buildId == FUN_BUILD_HOSPITAL or 
        buildId == FUN_BUILD_HOSPITAL then
            tbl[tostring(buildId)] = v:getProperty("para1")
        end
    end
    tbl["total"] = total
    tbl["e_73"] = CCCommonUtilsForLua:call("getEffectValueByNum", 73)
    tbl["e_2605"] = CCCommonUtilsForLua:call("getEffectValueByNum", 2605)
    tbl["e_2606"] = CCCommonUtilsForLua:call("getEffectValueByNum", 2606)
    tbl["e_57"] = CCCommonUtilsForLua:call("getEffectValueByNum", 57)
    tbl["e_5493"] = CCCommonUtilsForLua:call("getEffectValueByNum", 5493)
    tbl["hf"] = ActivityController:call("getHealEff")
    tbl["hl"] = ArmyController:call('getInstance'):call("getHospitalLimit")
    tbl["e_916"] = CCCommonUtilsForLua:call("getEffectValueByNum", 916)
    tbl["e_917"] = CCCommonUtilsForLua:call("getEffectValueByNum", 917)
    tbl["e_5492"] = CCCommonUtilsForLua:call("getEffectValueByNum", 5492)
    for k, v in pairs(tbl) do
        strUp = string.format("%s, %s=%s", strUp, k, v)
    end
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(_url), "url")
    dict:setObject(CCInteger:create(1), "requestType")
    dict:setObject(CCString:create(strUp), "postData")
    CCCommonUtilsForLua:call("httpRequest", dict)
end

function postErrorMessage(errMsg)
    dump("向服务器发送错误信息")
    CatchErrorController.getInstance():postError(errMsg.errMsg)
end
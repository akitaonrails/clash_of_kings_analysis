local ServerUpdateController = class("ServerUpdateController")

local s_instance = nil
function ServerUpdateController.getInstance()
    if not s_instance then
        s_instance = ServerUpdateController.new()
    end

    return s_instance
end

function ServerUpdateController:ctor()
    self.version = ""
    self.jsonResp = ""

    if GlobalDataCtr.checkIsGreenServer() then
        self.jKey = "ServerUpdateJsonRespGreen"
        self.vKey = "ServerUpdateJsonVersionGreen"
        self.url = "https://p1cok.elexapp.com/updatenotice_greenServer.php?"
    else
        self.jKey = "ServerUpdateJsonResp"
        self.vKey = "ServerUpdateJsonVersion"
        self.url = "https://p1cok.elexapp.com/updatenotice.php?"
    end
    
    self.delayTime = 10
    self.tEventKey = "ServerUpdateReqUrl"
end

function ServerUpdateController:delayReqUpdate()
    if CCCommonUtilsForLua:isFunOpenByKey("update_popup") then
       -- print("delayReqUpdate")
        local function callBack() self:reqUpdate() end
        DataController.TimeEventController:addTimeListener({
            key = self.tEventKey,
            _callBack = callBack,
            offTime = self.delayTime,
        })
    end
end

function ServerUpdateController:canShow()
    if isCrossServerNow() then return false end
    
    if CCCommonUtilsForLua:isFunOpenByKey("update_popup") == false then 
        return false 
    end
    
    local uid = PlayerInfoController:getUid()
    local jKey = string.join("", self.jKey, uid)
    self.jsonResp = cc.UserDefault:getInstance():getStringForKey(jKey, "")
    
    if self.jsonResp ~= "" then
        return true
    else
        return false
    end
end

function ServerUpdateController:showUpdateTimeView()
    -- body
    local uid = PlayerInfoController:getUid()
    local jKey =  string.join("RealTime", self.jKey, uid) 
    local  jsData = cc.UserDefault:getInstance():getStringForKey(jKey, "")
    local json = require("CommonLib.dkjson")
    local responseData = json.decode(jsData) 
    local view = Drequire("game.ServerUpdate.ServerUpdateTimeView").new(responseData)
    PopupViewController:addPopupView(view)
end

function ServerUpdateController:showUpdate()
    local json = require("CommonLib.dkjson")
    local responseData = json.decode(self.jsonResp) 

    local view = Drequire("game.ServerUpdate.ServerUpdateView").new(responseData)
    PopupViewController:addPopupView(view)
    local uid = PlayerInfoController:getUid()
    local jKey = string.join("", self.jKey, uid)
    cc.UserDefault:getInstance():setStringForKey(jKey, "")
    cc.UserDefault:getInstance():flush()
end

function ServerUpdateController:revertResp()
    local curView = PopupViewController:call("getCurrentPopupView")
    if curView and curView.__cname and curView.__cname == "ServerUpdateView" then
        local uid = PlayerInfoController:getUid()
        local jKey = string.join("", self.jKey, uid)
        cc.UserDefault:getInstance():setStringForKey(jKey, self.jsonResp)
        cc.UserDefault:getInstance():flush()
    end
end

function ServerUpdateController:parseResponse(responseData, jsonResp)
    -- dump(responseData, "ServerUpdateController:parseResponse")
    if responseData and responseData.version then
        local uid = PlayerInfoController:getUid()
        local jKey = string.join("", self.jKey, uid)
        local vKey = string.join("", self.vKey, uid)
        cc.UserDefault:getInstance():setStringForKey(jKey, jsonResp)
        cc.UserDefault:getInstance():setStringForKey(vKey, responseData.version)

        --避免已经上线的功能出问题，单独存储
        local jRealTimeKey = string.join("RealTime", self.jKey, uid)
        cc.UserDefault:getInstance():setStringForKey(jRealTimeKey, jsonResp)
        cc.UserDefault:getInstance():flush()
    end
end

function ServerUpdateController:getUpdateDataRealTime()
    -- body
    local uid = PlayerInfoController:getUid()
    local jKey =  string.join("RealTime", self.jKey, uid)
    local  jsData = cc.UserDefault:getInstance():getStringForKey(jKey, "")

    if jsData ~= "" then
        return true
    else 
        return false
    end  
end

function ServerUpdateController:reqUpdate()

    local uid = PlayerInfoController:getUid()
    local vKey = string.join("", self.vKey, uid)
    local version = cc.UserDefault:getInstance():getStringForKey(vKey, "")

    local param =
    {   
        ["version"] = version,
        ["lang"] = LocalController:call("getLanguageFileName"),
    }

    local _url = self.url
    for k, v in pairs(param) do
        _url = string.join("", _url, "&", k, "=", v)
    end
  

    local json = require("CommonLib.dkjson")
    local function _func(jsonResp)
        if jsonResp then
            local responseData = json.decode(jsonResp)  
            self:parseResponse(responseData, jsonResp)
        end
    end

    local _handler = luaRegisterHandler(_func)

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(_url), "url")
    dict:setObject(CCInteger:create(1), "requestType")
    dict:setObject(CCInteger:create(_handler), "luaFunc")    
    CCCommonUtilsForLua:call("httpRequest", dict)
end

function ServerUpdateController:purge()
    s_instance = nil
end

return ServerUpdateController

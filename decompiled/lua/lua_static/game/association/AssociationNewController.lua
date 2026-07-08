-- 新邮箱绑定控制类
local AssociationNewController = class("AssociationNewController")
local _AssociationNewController_ = _AssociationNewController_ or nil

-----------------------1.页面信息-----------------------------
local AssociationInfoCommand = class("AssociationInfoCommand", LuaCommandBase)
function AssociationInfoCommand:create()
    local ret = AssociationInfoCommand.new()
    ret:initWithName("newBindInfo.data")
    return ret
end

function AssociationInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgAssociationInfoCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------2.邮箱发送验证码-----------------------------
local AssociationSendCodeCommand = class("AssociationSendCodeCommand", LuaCommandBase)
function AssociationSendCodeCommand:create(params)
    local ret = AssociationSendCodeCommand.new()
    ret:initWithName("newBindInfo.sendCode")
    ret:putParam("email", CCString:create(params.email))
    ret:putParam("type", CCInteger:create(params.type))
    ret.type = params.type
    return ret
end

function AssociationSendCodeCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    params:setObject(CCString:create(self.type), "type")
    CCSafeNotificationCenter:postNotification("MsgAssociationSendCodeCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------3.绑定邮箱-----------------------------
local AssociationBindMailCommand = class("AssociationBindMailCommand", LuaCommandBase)
function AssociationBindMailCommand:create(params)
    local ret = AssociationBindMailCommand.new()
    ret:initWithName("newBindInfo.bindMail")
    ret:putParam("email", CCString:create(params.email))
    ret:putParam("phone", CCString:create(params.phone))
    ret:putParam("code", CCString:create(params.code))
    ret:putParam("information", CCString:create(params.information))
    return ret
end

function AssociationBindMailCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201329"))
    AssociationNewController.getInstance().isBind = true
    CCSafeNotificationCenter:postNotification("MsgAssociationBindMailCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------4.重新选择-----------------------------
local AssociationReChooseCommand = class("AssociationReChooseCommand", LuaCommandBase)
function AssociationReChooseCommand:create(params)
    local ret = AssociationReChooseCommand.new()
    ret:initWithName("newBindInfo.reselect")
    ret:putParam("information", CCString:create(params.information))
    return ret
end

function AssociationReChooseCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgAssociationReChooseCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------5.绑定手机-----------------------------
local AssociationBindPhoneCommand = class("AssociationBindPhoneCommand", LuaCommandBase)
function AssociationBindPhoneCommand:create(params)
    local ret = AssociationBindPhoneCommand.new()
    ret:initWithName("newBindInfo.bindPhone")
    ret:putParam("phone", CCString:create(params.phone))
    ret:putParam("email", CCString:create(params.email))
    return ret
end

function AssociationBindPhoneCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgAssociationBindPhoneCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------6.解除绑定-----------------------------
local AssociationUnBindMailCommand = class("AssociationUnBindMailCommand", LuaCommandBase)
function AssociationUnBindMailCommand:create(params)
    local ret = AssociationUnBindMailCommand.new()
    ret:initWithName("newBindInfo.untieMail")
    ret:putParam("code", CCString:create(params.code))
    ret:putParam("email", CCString:create(params.email))
    return ret
end

function AssociationUnBindMailCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    AssociationNewController.getInstance().isBind = false
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("9201332"))
    CCSafeNotificationCenter:postNotification("MsgAssociationUnBindMailCommand", params)
    return true
end
-----------------------------------------------------------------

function AssociationNewController.getInstance()
    if not _AssociationNewController_ then
        _AssociationNewController_ = AssociationNewController.new()
    end
    return _AssociationNewController_
end

function AssociationNewController:ctor()
    self.rewardData = {}
    self.favoriteItem = {}
    self.isBind = nil
end

function AssociationNewController:purge()
    self.rewardData = nil
    self.favoriteItem = nil
    self.isBind = nil
end

function AssociationNewController:requestBindInfoData()
    local reqCmd = AssociationInfoCommand:create()
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AssociationNewController:requestSendCode(params)
    local reqCmd = AssociationSendCodeCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AssociationNewController:requestBindMail(params)
    local reqCmd = AssociationBindMailCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AssociationNewController:requestReChoose(params)
    local reqCmd = AssociationReChooseCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AssociationNewController:requestBindPhone(params)
    local reqCmd = AssociationBindPhoneCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AssociationNewController:requestUnBindMail(params)
    local reqCmd = AssociationUnBindMailCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function AssociationNewController:getBindStatus()
    if self.isBind == nil then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        if playerInfo then
            self.isBind = playerInfo:getProperty("isMailBind")
        else
            self.isBind = false
        end
    end
    return self.isBind
end

function AssociationNewController:setChooseItemInfo(allItem, favoriteItem)
    local tblAll = string.split(allItem, "|")
    local tblFavorite = string.split(favoriteItem, "|")
    self.favoriteItem = {}
    for i=1, #tblAll do
        local temTbl = {isChoose=0, itemDialog=tblAll[i]}
        for j=1, #tblFavorite do
            if tblAll[i] == tblFavorite[j] then
                temTbl.isChoose = 1
                break
            end
        end
        table.insert(self.favoriteItem, #self.favoriteItem+1, temTbl)
    end
end

function AssociationNewController:showRewardView(rewardId)
    XEvtTimer:getRewardById(rewardId, function(rwdData)
        self.rewardData = rwdData
        postNotification("MsgGetBindReward")
    end)
end

function AssociationNewController:initEditBox(editNode, inputType)
    editNode:removeAllChildren()
	--输入框
	local editSize = editNode:getContentSize()
	local sprite9 = CCLoadSprite:call("createScale9Sprite", "frame_3.png")
    local editBox = CCEditBox:create(editSize, sprite9)
    local inputLen = 20
    if inputType == 1 then -- 数字
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    elseif inputType == 2 then -- 邮箱
        inputLen = 40
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_EMAILADDR)
    else
        editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    end
	-- editBox:setText(getLang(""))
	editBox:setMaxLength(inputLen)
	editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
	editBox:setFontColor(cc.c3b(255, 255, 255))
	editBox:setFontSize(20)
	editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
	editNode:addChild(editBox)

	local function editCB(strEventName,pSender)
		if tostring(pSender) == "began" then
			-- self.m_editOpen = true
		elseif tostring(pSender) == "ended" then
			
		elseif tostring(pSender) == "return" then
			
        elseif tostring(pSender) == "changed" then
            
            -- 输入内容改变时调用
            editBox:setFontColor(cc.c3b(255, 255, 255))
			editBox:setText(editBox:getText())
		end
	end
    editBox:registerScriptEditBoxHandler(editCB) 
    return editBox
end

function AssociationNewController:getCountryPhoneConfig()
    local phoneZoneConfig = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("mail_binding_phone")
    local userBanner = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("userBanner")
    if xmlData then
        for k,v in pairs(xmlData) do
			local oneData = v
            oneData.ct = v.country
            oneData.ph = v.phoneZone 
            if v.country == userBanner then
                oneData.choose = 1 
            else
                oneData.choose = 0 
            end
            table.insert(phoneZoneConfig, #phoneZoneConfig+1, oneData)
        end
        table.sort(phoneZoneConfig, function (a, b)
            return a.choose > b.choose
        end)
    end
    return phoneZoneConfig
end

function AssociationNewController:isEntranceOpen()
    local userBanner = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("userBanner")
    local k1 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "mail_binding", "k1")
    local tbl = string.split(k1, ";")
    return  not table.contains(tbl, userBanner)
end

return AssociationNewController

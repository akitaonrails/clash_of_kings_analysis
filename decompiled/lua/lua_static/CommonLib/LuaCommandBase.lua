require("lua_static.CommonLib.externPlus")
require("lua_static.CommonLib.LuaCmdController")

-- 客户端2.7.0以后才加的

LuaCommandBase = class("LuaCommandBase")

function LuaCommandBase:ctor( name )

	-- 兼容老版本
	if nil == name then
		return
	end

	self:initWithName(name)
end

function LuaCommandBase:initWithName( name )
	self.name = name
	if nil == self.data then
		self.data = CCDictionary:create()
		local t = tolua.cast(self.data, "cc.Ref")
		t:retain()
	end
end

--MM: 同名快捷函数。
function LuaCommandBase:sendAndRelease()
	self:send()
end

function LuaCommandBase:send()
	LuaCmdController.getInstance():sendCmd(self)
end

function LuaCommandBase:setErrorCallBack(callBack)
	self.errorCallBackFun = callBack
end

function LuaCommandBase:putParam( key, object )
	if nil == self.data then
		self.data = CCDictionary:create()
		local t = tolua.cast(self.data, "cc.Ref")
		t:retain()
	end
	self.data = tolua.cast(self.data, "CCDictionary")
	self.data:setObject(object, key)
end

function LuaCommandBase:releaseData()
	if nil == self.data then
		return 
	end
	local ref = tolua.cast(self.data, "cc.Ref")
	ref:release()
	-- MyPrint(ref:getReferenceCount())
	self.data = nil
end

--MM: 2016.12.15
--该函数使用方式：判断1号返回值的type，若为boolean，直接返回该boolean值即可；若不为boolean，一定是table。2号返回值则是table的ccdict复刻版。
--新增的2号返回值为ccdict，因为在handleReceive函数中，存在旧有函数需要接受ccdict来作为参数，与1号返回值table的数据内容是一样的。
--isHint:是否显示提示，用来强行无视该消息的错误码，默认true。
function LuaCommandBase:parseMsg(dict, isHint)
	-- if nil == dict then --MM: 如果新消息是空，改为返回true，这样可以由Center删除该消息，不至于累积。
	-- 	return true
	-- end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= self.name then
		return false
	end

	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	local tbl = dictToLuaTable(params)
	-- dump(tbl) --MM: 打出的内容略多，默认关闭。如果需要调试使用，请自行打开！
	if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
		-- dump(self.name.. " create errorCode.." .. tbl.errorCode) --略多
		if self.errorCallBack then
			self:errorCallBack(tbl)
		elseif self.errorCallBackFun then 
			self.errorCallBackFun(tbl)
		else
			isHint = nil == isHint and true or isHint
			if isHint then
				if tbl.errorCode == "160638" then
					local param = tbl.num
					LuaController:flyHint("", "", getLang(tbl.errorCode, param))
				elseif tbl.errorCode == "52525359" or tbl.errorCode == "52525654" then 
					LuaController:flyHint("", "", getLang(tbl.errorCode, tbl.day))
				elseif tbl.errorCode == "52525358" then 
					LuaController:flyHint("", "", getLang(tbl.errorCode, tbl.pw))
				elseif tbl.errorCode == "52525428" then 
					LuaController:flyHint("", "", getLang(tbl.errorCode, tbl.cdTime))
				elseif tbl.errorCode == "52525446" then 
					LuaController:flyHint("", "", getLang(tbl.errorCode, tbl.fightMoveCityTime))
				elseif tbl.errorCode == "52248213" then 
					LuaController:flyHint("", "", getLang(tbl.errorCode, tbl.turn))
				else
					local gmFlag = PlayerInfoController:getGmFlag()
					if gmFlag == 1 then
						LuaController:flyHint("", "", getLang(tbl.errorCode)..self.name)
					else
						LuaController:flyHint("", "", getLang(tbl.errorCode))
					end
				end
			end

			if CCCommonUtilsForLua:isFunOpenByKey("client_cmd_exception") and tbl.errorCode == "E000000" then
				LogController:call("postExceptionEvent", cmdname, tbl.errorCode)
			end
		end
		return true
	end
	return tbl, params
end



function LuaCommandBase:handleReceive( dict )
	-- override me !!!!!
	return false
end
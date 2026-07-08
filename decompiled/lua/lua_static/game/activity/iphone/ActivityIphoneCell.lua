ActivityIphoneCell = class("ActivityIphoneCell", function (  )
	return cc.Node:create()
end)

local function getUrl(  )
	MyPrint("getUrl")
	local url = "http://morethan.cc/wap/cok/"
	local _gameUid = cc.UserDefault:getInstance():getStringForKey("game_uid", "")
	local _uuid = cc.UserDefault:getInstance():getStringForKey("account_uuid", "")

	local md5 = require("CommonLib.md5")
	local key = "268nvt0x75z_m8rmklnvffhr0000gn" .. _gameUid .. _uuid
	local d = string.trim(md5.sumhexa(key))
	-- MyPrint("d : ", d)
  	local s1 = string.sub(d, 1, 8)
  	local s2 = string.sub(d, 9, 16)
  	local s3 = string.sub(d, 17)
  	-- MyPrint("s1: ", s1)
  	-- MyPrint("s2: ", s2)
  	-- MyPrint("s3: ", s3)

 	s3 = string.reverse(s3)
 	-- MyPrint("r s3: ", s3)
    d = s2 .. s3 .. s1
    -- MyPrint("d")
    local wtime = LuaController:call("getWorldTime")
    local stTime = tostring(wtime)

    local md5_2 = require("CommonLib.md5")
    local t_md5_str = string.trim(md5_2.sumhexa("Dfa3$56#@455^421liewang" .. _gameUid .. _uuid .. stTime .. d))

    local pstr = "http://morethan.cc/access/cokindex?uid=" .. _gameUid .. "&uuid=" .. _uuid .. "&sig=" .. d .. "&lang="
    pstr = pstr .. CCCommonUtilsForLua:call("getLanguage") .. "&time=" .. stTime .. "&token=" .. t_md5_str .. "&ref=" .. url
    
    MyPrint("pstr .. ", pstr)
    return pstr
end


function ActivityIphoneCell:ctor(  )
	-- 152227  立即抢购
	local btn = cc.ControlButton:create(getLang("152227"), "Helvetica", 22)
	btn:setPreferredSize(cc.size(200, 60))
	btn:setAnchorPoint(cc.p(0.5, 0.5))
	CCCommonUtilsForLua:call("setButtonSprite", btn, "btn_green3.png")

	local function onSure( ... )
		MyPrint("onSure")

		-- 138173    您当前版本过低，需更新至{0}或以上版本。
		if CCCommonUtilsForLua:call("checkVersion", "2.29.3") == false then
			CCCommonUtilsForLua:call("flyText", getLang("138173", "2.29.3"))
			return
		end

		local pstr = getUrl()
		GameController:call("goTurntoUrl", pstr)
	end

	btn:addHandleOfControlEvent(onSure, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
	self:addChild(btn)

	self:setPosition(cc.p(269, 31))
end
-- @Author: tangwen
-- @Date:   2019-07-03 17:08:03
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-08-16 18:04:53
local Use_Fake = false and LUA_DEBUG == 1

local AllianceFlagMgr = class("AllianceFlagMgr")

local _instance = nil
function AllianceFlagMgr.getInstance()
    if _instance == nil then
        _instance = AllianceFlagMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function AllianceFlagMgr:ctor()
	self.m_onFlagInfoEvent =      utils.getEventClass():new()
	self.m_onChangeFlagEvent =      utils.getEventClass():new()

	self.m_onFlagInfoEvent:add(self.onFlagInfoResp,self)
end

function AllianceFlagMgr:getChangeFlagEvent(  )
	return self.m_onChangeFlagEvent
end

function AllianceFlagMgr:purge(  )
	-- _instance = nil
end

function AllianceFlagMgr:isOpen(  )
	return true
end

local FlagInfoCmd = class("FlagInfoCmd", LuaCommandBase)
function FlagInfoCmd:ctor()
    dump("FlagInfoCmd:ctor()")
    self.super.ctor(self, "allianceicon.data")
end

function FlagInfoCmd:handleReceive(dict)

    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- utils.dump(tbl,"FlagInfoCmd:handleReceive~~~~")

    local mgrIns = AllianceFlagMgr.getInstance()
    mgrIns:refreshData(tbl)
    mgrIns.m_onFlagInfoEvent:emit(tbl)
    return true
end

local ChangeFlagCmd = class("ChangeFlagCmd", LuaCommandBase)
function ChangeFlagCmd.create(iconId)
    dump(iconId,"ChangeFlagCmd:ctor()")
    local ret = ChangeFlagCmd.new()
    ret:initWithName("allianceicon.changeicon")
    ret:putParam("iconId",CCString:create(iconId))
    return ret
end

function ChangeFlagCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    -- utils.dump(tbl,"ChangeFlagCmd:handleReceive~~~~")
    local mgrIns = AllianceFlagMgr.getInstance()
    mgrIns:refreshData(tbl)
    mgrIns.m_onChangeFlagEvent:emit(tbl)

    return true
end

function AllianceFlagMgr:showFlagView(  )
	local view = nil
	local af = self:getAllFlag()
	if self:isOpen() and af then
		if CCCommonUtilsForLua:isFunOpenByKey("alliance_icon_honor") then
			view = Drequire("game.alliance.AllianceFlag.AllianceFlagView"):create(af)
		else
			view = Drequire("game.alliance.AllianceFlag.AllianceCheckView"):create(af)
		end
		
		
    	PopupViewController:addPopupView(view)
	end
	return view
end

function AllianceFlagMgr:getAllFlag(  )
	if Use_Fake then
		return utils.jsonDecode([[
	               {"addingTime":"1565789615","_cok_":"789326000086","infoDic":{},"iconArray":[{"iconName":"AllianceFlag2_face","buffEffect":"1011;1|1011;3|1012;5","startTime":"1565702288767","bufferStartTime":"1565702288767","lockType":"1","changePrice":"2000","buffHour":"20000","iconId":"22600016"},{"iconName":"Blood","buffEffect":"1011;1|1011;3|1012;5","startTime":"1565702288767","bufferStartTime":"1565702288767","lockType":"0","changePrice":"1000","buffHour":"20000","iconId":"22600000"},{"iconName":"Snow","buffEffect":"","startTime":"1565702288771","bufferStartTime":"1565702288771","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600001"},{"iconName":"Warhammer","buffEffect":"","startTime":"1565702288773","bufferStartTime":"1565702288773","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600002"},{"iconName":"Tree","buffEffect":"","startTime":"1565702288774","bufferStartTime":"1565702288774","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600003"},{"iconName":"Cure","buffEffect":"","startTime":"1565702288816","bufferStartTime":"1565702288816","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600004"},{"iconName":"Death","buffEffect":"","startTime":"1565702288817","bufferStartTime":"1565702288817","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600005"},{"iconName":"Fire","buffEffect":"","startTime":"1565702288819","bufferStartTime":"1565702288819","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600006"},{"iconName":"Ocean","buffEffect":"","startTime":"1565702288820","bufferStartTime":"1565702288820","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600007"},{"iconName":"Sun","buffEffect":"1010;1|1011;3|1012;5|1012;1","startTime":"1565702288821","bufferStartTime":"1565702288821","lockType":"0","changePrice":"1000","buffHour":"20000","iconId":"22600008"},{"iconName":"Wolf","buffEffect":"","startTime":"1565702288853","bufferStartTime":"1565702288853","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600009"},{"iconName":"Angel","buffEffect":"","startTime":"1565702288855","bufferStartTime":"1565702288855","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600010"},{"iconName":"Cattle","buffEffect":"","startTime":"1565702288895","bufferStartTime":"1565702288895","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600011"},{"iconName":"FireWolf","buffEffect":"","startTime":"1565702288897","bufferStartTime":"1565702288897","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600012"},{"iconName":"Grail","buffEffect":"","startTime":"1565702288898","bufferStartTime":"1565702288898","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600013"},{"iconName":"Knight","buffEffect":"","startTime":"1565702288933","bufferStartTime":"1565702288933","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600014"},{"iconName":"Spain","buffEffect":"","startTime":"1565702288935","bufferStartTime":"1565702288935","lockType":"0","changePrice":"1000","buffHour":"0","iconId":"22600015"}]}
	            ]]).iconArray
	else
		return self.m_curData and self.m_curData.iconArray
	end
end
function AllianceFlagMgr:getTapData( tapTag )
	if not self.tapData  then
		self.tapData = {}
	end
	if self.tapData[tapTag] then
		return  self.tapData[tapTag]
	end
	
	local config = self:getLocalData()
	for i,v in ipairs(self:getAllFlag()) do

	   local type = config and config[v.iconId].type or ""
		if name ~= "" and tonumber(type) == tapTag - 1 then
			if not self.tapData[tapTag] then
				self.tapData[tapTag] = {}
			end
			table.insert(self.tapData[tapTag],v)
		end
	end
	return self.tapData[tapTag]
end
function AllianceFlagMgr:requestInfo(  )
	if Use_Fake then
		self:showFlagView()
	else
		FlagInfoCmd.create():send()
	end
end

function AllianceFlagMgr:requestChange( flagIconId )
	ChangeFlagCmd.create(flagIconId):send()
end

function AllianceFlagMgr:onFlagInfoResp( res )
	self:showFlagView()
end

function AllianceFlagMgr:refreshData( res )
    self.m_curData = self.m_curData or {}
    for k,v in pairs(res) do
        self.m_curData[k] = v
	end
	self.donateNum = {}
end

function AllianceFlagMgr:reqDonate(iconId,item,res,type)
	
	local param = {{"iconId",CCString:create(iconId)}}
	if item then
		table.insert(param,{"item",item})
	end
	if res then
		table.insert(param,{"res",res})
	end
	
	utils.requestServer( 'allianceicon.donate', 
	        param, nil, function ( tbl )
			--dump(tbl,"AllianceFlagMgr:reqDonate------",10)
			local all_d = self:getAllFlag()
			if not table.isNilOrEmpty( all_d ) then
				local f = table.find(all_d,function ( cur )
					return cur.iconId == iconId
				end)
				if f then
					 f.startTime = tbl.startTime
					 f.res = tbl.res
					 f.itemArr = tbl.itemArr
					 self.tapData = {}
				end
			end
			
			CCSafeNotificationCenter:postNotification("AllianceFlagView_refresh")
	   end )

end

function AllianceFlagMgr:attachParticleOnFlag(ref,flagName)
	local parent = tolua.cast(ref,"cc.Node")
    if not parent then
        return false
    end
    -- cclog("should attachParticleOnFlag,,,")
	local len = string.len(flagName)
	flagName = string.sub(flagName,1,len-4)
	local flagInfo = self:findLocalFlagInfo(flagName)
    if not flagInfo then 
		return 
	end
	parent:removeAllChildren()
	local flagId = flagInfo.id
	self:createFlagSpine(parent,flagId)
end

function AllianceFlagMgr:postHandleFlag( ref , flagName)
	-- cclog("AllianceFlagMgr:postHandleFlag( ref )")
	local parent = tolua.cast(ref,"cc.Sprite")
    if not parent then
        return false
    end

    local flagInfo = self:findLocalFlagInfo(flagName)
    if flagInfo then
    	local flagId = flagInfo.id
    	local isNewFlag = self:isNewFlag(flagId)
    	if isNewFlag then
    		local flag_spine = self:createFlagSpine(parent,flagId)
    		if flag_spine then
    			parent:setOpacity(0)
    			local ts = parent:getContentSize()
    			flag_spine:setPositionX(ts.width/2)
    		end
    	end
    end
    -- cclog("postHandleFlag %s",flagName)
end

function AllianceFlagMgr:createFlagSpine( node,flagId )
	-- cclog("AllianceFlagMgr:createFlagSpine")
	if not node or not tolua.cast(node,"cc.Node") then
		-- cclog("createFlagSpine,return")
		return
	end

	local flag_cfg = self:getFlagSpinConfigById(flagId)
	if table.isNilOrEmpty(flag_cfg) then
		-- cclog("createFlagSpine,return")
		return
	end

	local fId,skinname,actname = flag_cfg.iconId,flag_cfg.skinname,flag_cfg.actname
	if not skinname or not actname then
		-- cclog("createFlagSpine,return")
		return
	end

	local fileUtils = cc.FileUtils:getInstance()
	local wpath = fileUtils:getWritablePath()
	local dpath = wpath .. "dresource/"

	-- skinname = string.gsub(skinname,"_face_face","_face")
	local json = string.format("%sskinparticle/%s.json",dpath,skinname)
	-- dpath .. "skinparticle/battlePassBox.json"
	local atlas = string.format("%ssk_%s.atlas",dpath,skinname)
	-- dpath .. "sk_battlePassBox_face.atlas"
	-- cclog("flag spine file %s",json)
	if fileUtils:isFileExist(json) and fileUtils:isFileExist(atlas) then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, actname, true) --初始状态都是待机
			node:addChild(animationObj)

			return animationObj
		end
	else
		-- cclog("no flag spine file %s",skinname)
	end
end

function AllianceFlagMgr:getFlagSpinConfigById( flagId )
	local ld = self:getLocalData()
	if ld and ld[flagId] then
		return ld[flagId]
	end
	return {id=flagId,skinname="AllianceFlag2_face",actname="animation"}
end

function AllianceFlagMgr:getLocalData(  )
	local ld = self.m_localData
	if not ld then
		ld = CCCommonUtilsForLua:getGroupByKey("alliance_icons")
		if not table.isNilOrEmpty(ld) then
			self.m_localData = ld
		end
	end

	return ld
end

function AllianceFlagMgr:findLocalFlagInfo( iconName )
	local ld = self:getLocalData()
	if ld then
		local t = table.find(ld,function ( cur )
			return cur.icon_name == iconName
		end)

		return t
	end
end

function AllianceFlagMgr:isOldFlag( flagId )
	return not self:isNewFlag(flagId)
end

function AllianceFlagMgr:isNewFlag( flagId )
	local all_d = self:getAllFlag()
	if not table.isNilOrEmpty( all_d ) then
		local f = table.find(all_d,function ( cur )
			return cur.iconId == flagId
		end)
		if f then
			return f.lockType == '1'
		end
	end

	local ld = self:getLocalData()
	if not table.isNilOrEmpty(ld) then
		local lInfo = ld[flagId]
		return not string.isNilOrEmpty(lInfo.skinname) or not string.isNilOrEmpty(lInfo.actname)
	end

	return false
end

function AllianceFlagMgr:getAllianceInfo(  )
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    return allianceInfo
end

function AllianceFlagMgr:getCurrentFlag(  )
    local allianceInfo = self:getAllianceInfo()
    if allianceInfo then
    	return allianceInfo:call("getAllianceIcon")
    end
end

function AllianceFlagMgr:hasChangeFlagPermission(  )
    local allianceInfo = self:getAllianceInfo()
    local rank = allianceInfo:getProperty("rank")
    local CHANGE_BANNER = 1
	local hasRight = AllianceManager:call("checkRight",CHANGE_BANNER,rank)
	-- cclog("hasChangeFlagPermission %s",hasRight)
	return hasRight
end

function AllianceFlagMgr:updateFlagIconForCpp( flagIcon )
	-- cclog("updateFlagIconForCpp %s",flagIcon)
	if not string.isNilOrEmpty(flagIcon) then
		local allianceInfo = self:getAllianceInfo()
		allianceInfo:setProperty("icon",flagIcon)
		-- local dict = CCDictionary:create()
		-- dict:setObject(CCString:create(flagIcon),"icon")
		-- allianceInfo:call("updateAllianceInfo", dict)

		CCSafeNotificationCenter:postNotification("msg_change_alliance_icon")
	end
end

function AllianceFlagMgr:flagIsLock( info )
	local isLock = string.isNilOrEmpty(info.bufferStartTime) or tonumber(info.bufferStartTime or "0") <= 0
	return isLock
end

function AllianceFlagMgr:getGoodsIdByFlagId( flagId )
	local info = self:getFlagSpinConfigById(flagId)
	return info and info.goods_id
end

return AllianceFlagMgr
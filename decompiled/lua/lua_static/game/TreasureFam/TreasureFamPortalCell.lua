local TreasureFamPortalCell = class("TreasureFamPortalCell", function()
    return cc.Layer:create()
end)


local TreasureFamLevelSelectCmd = class("TreasureFamLevelSelectCmd", LuaCommandBase)
function TreasureFamLevelSelectCmd.create(level)
    MyPrint("TreasureFamLevelSelectCmd.create", level)
    local ret = TreasureFamLevelSelectCmd.new()
    ret:initWithName("select.treasureFam.level")
    ret:putParam("level", CCInteger:create(level))
    return ret
end

function TreasureFamLevelSelectCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("TreasureFamLevelSelectCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_level_selected_callback", params)
    return true
end

function TreasureFamPortalCell:create(idx)
    local ret = TreasureFamPortalCell.new()
    Drequire("game.TreasureFam.TreasureFamPortalCell_ui"):create(ret)
    return ret
end

function TreasureFamPortalCell:refreshCell(info , idx)
	CCLoadSprite:call("loadDynamicResourceByName", "TreasureFam_face")
	
	self.m_info = info
	self.m_idx = idx
	self.m_levelId = TreasureFamManager:getLevelIdByLevel(idx+1)
	local name = CCCommonUtilsForLua:getPropById(self.m_levelId, "name")
	self.ui.m_desLabel:setString(getLang(name))
	local spr = CCLoadSprite:call("createSprite", "BG_fam_2.png")
	if info ~= 0 then
		CCCommonUtilsForLua:call("setSpriteGray", spr, false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_goButton, getLang("105850"))
		CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_goButton, "BTN_huanganniu.png")
	else
		CCCommonUtilsForLua:call("setSpriteGray", spr, true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_goButton, getLang("137531")) --137531=挑战
		CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_goButton, "BTN_lvanniu.png")
	end
	self.ui.m_bgNode:addChild(spr)
	local speed = CCCommonUtilsForLua:getPropById(self.m_levelId, "yield_speed")
	self.ui.m_speedLabel:setString(getLang("108869",speed))
end

function TreasureFamPortalCell:onEnter(  )
end

function TreasureFamPortalCell:onExit( )
end

function TreasureFamPortalCell:onEnterFrame()

end

-- 9441920=是否确认进入{0}层矿区\n选择矿区后必须重置秘境才可以更换矿区
function TreasureFamPortalCell:onGoButtonClick()
	if self.m_info == 0 then
		local view = Drequire("game.TreasureFam.TreasureFamMonsterView"):create(self.m_levelId)
		PopupViewController:addPopupInView(view)
		return
	end

	local function goNow( )
		local function fun(  )
			local cmd = TreasureFamLevelSelectCmd.create(self.m_idx+1)
			cmd:send()
		end

		local levelId = TreasureFamManager:getLevelIdByLevel( tonumber(self.m_idx) +1 )
		local isSavetyZone = CCCommonUtilsForLua:getPropById(levelId, "safety_zone")
		if isSavetyZone == "1" then
			YesNoDialog:call("show", getLang("4512061", self.m_idx+1), cc.CallFunc:create(fun)) -- 4512061=您当前选择的是第{0}层秘境矿区，在此区域内不能进行掠夺。
		else
			YesNoDialog:call("show", getLang("4512062", self.m_idx+1), cc.CallFunc:create(fun)) -- 4512062=您当前选择的是第{0}层秘境矿区，在此区域内可以进行掠夺。
		end
	end

	local levelId = TreasureFamManager:getLevelIdByLevel( tonumber(self.m_idx) +1 )
	local name = CCCommonUtilsForLua:getPropById(levelId, "name")
	local text1 = getLang("9441920", getLang(name))
	local function confirmReset1()
		goNow()
	end
	local dia = YesNoDialog:call("show", text1, cc.CallFunc:create(confirmReset1))
end


return TreasureFamPortalCell
local DragonDataLeaderboardViewCellType = {
    player 			= 1,-- 玩家
    alliance 	    = 2,-- 联盟
}

local DragonBattle8OverDataCommand = class("DragonBattle8OverDataCommand", LuaCommandBase)
function DragonBattle8OverDataCommand:create(callback)
	MyPrint("DragonBattle8OverDataCommand:create")
    local ret = DragonBattle8OverDataCommand.new()
	ret:initWithName("dragonBattle8.overData")
    ret.m_funcSucc = callback
    return ret
end
function DragonBattle8OverDataCommand:handleReceive( dict )
	local flag, params = self:parseMsg(dict, false)
    Dprint("DragonBattle8OverDataCommand:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("DragonBattle8OverDataCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

    if self.m_funcSucc ~= nil then
        self.m_funcSucc(flag)
    end
    return true
end

local DragonDataLeaderboardViewCell = class("DragonDataLeaderboardViewCell",function() return cc.Layer:create() end)

function DragonDataLeaderboardViewCell:create(ctrl, name, title, param)
    local cell = DragonDataLeaderboardViewCell.new()
    Drequire("game.dragonBattle.S11.DragonDataLeaderboardViewCell_ui"):create(cell)
    cell:initView(ctrl, name, title, param)
    return cell
end

function DragonDataLeaderboardViewCell:initView(ctrl, typeData, data, title)
    self.m_ctrl = ctrl
    self.ui.m_title:setString(title)

    if typeData.type == DragonDataLeaderboardViewCellType.player then
        if data.mvpUserName then
            self.ui.m_name:setString(data.mvpUserName)
            self.ui.m_icon:addChild(self:createIcon(data))
        else
            self.ui.m_name:setString(getLang("52525643"))
            self.ui.m_icon:addChild(self:createIcon(data))
            local icon = CCLoadSprite:call("createSprite", 'g044.png', CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
		    CCCommonUtilsForLua:setSpriteMaxSize(icon, 74, true)
		    self.ui.m_icon:addChild(icon)
        end
    else
        if data[typeData.sid] then
            self.m_ctrl:setAllianceFlag(data[typeData.icon], self.ui.m_icon, 100)
            self.ui.m_name:setString(string.format("#%d %s", data[typeData.sid],  data[typeData.name])) 
        else
            self.m_ctrl:setAllianceFlag("", self.ui.m_icon, 100)
            self.ui.m_name:setString(getLang("52525643")) 
        end
    end

    local size = self.ui.m_title:getContentSize()
    if size.width > 390 then
        local labelName = cc.Marquee:createEasy(title, {x=0, y=0, width=390, height=size.height}, 15, 8)
        local x, y = self.ui.m_title:getPosition()
        labelName:setPosition(cc.p(x, y))
        labelName:setAnchorPoint(ccp(0, 0.5))
        labelName:setColor(cc.c3b(164, 135, 104))
        self.ui.m_title:getParent():addChild(labelName)
        self.ui.m_title:setVisible(false)
    end
end

function DragonDataLeaderboardViewCell:createIcon(param)
    local info_pic      = param.mvpUserPic or ""
    local info_picVer   = tonumber(param.mvpUserPicVer)
    local info_uid      = param.mvpUserUid or ""
    local info_picfraId = param.mvpUserPicfraId or ""
    return CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 70)
end


local DragonDataLeaderboardView = class("DragonDataLeaderboardView", function()
    return cc.Layer:create()
end)

function DragonDataLeaderboardView:create(ctrl)
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS11_ditu_face")
    local view = DragonDataLeaderboardView.new()
    Drequire("game.dragonBattle.S11.DragonDataLeaderboardView_ui"):create(view, 0)
    view:initView(ctrl)
    return view
end

function DragonDataLeaderboardView:initView(ctrl)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 205, true)
    CCLoadSprite:call("doResourceByCommonIndex", 307, true)
    self.m_ctrl = ctrl

    local winSize = cc.Director:sharedDirector():getIFWinSize()
    if winSize.height <= 1139 then
        self.ui.m_node:setPositionY(-150)
        self.ui.m_listBg:setPositionY(400)
    end

    GameController:call("getInstance"):call("showWaitInterface")
    local function laFunc(dictTable)
        GameController:call("getInstance"):call("removeWaitInterface")
        self:setView(dictTable)
    end
    local cmd = DragonBattle8OverDataCommand:create(laFunc)
    cmd:sendAndRelease()

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_list:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setAnchorPoint(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(false)
    self.ui.m_list:addChild(scrollView)
    self.m_scrollView = scrollView

    local spine =  utils.createSpineAnimation("sk_dbS11_face_ditu.atlas","dbS11_shuju_ditu_tx.json")
    if spine then 
        spine:setAnimation(0, "animation", true)
        self.ui.m_spineNode:addChild(spine)
    end 
end

function DragonDataLeaderboardView:setView(dictT)
    if not dictT then
        return
    end

    local array = dictT["teams"]
    local widthArray = {130, 120, 115}
    table.sort( array, function(a, b)
        return (tonumber(a.finalRank) or 0) < (tonumber(b.finalRank) or 0)
    end)
    for i,v in ipairs(array) do
        self.m_ctrl:setAllianceFlag(v.icon, self.ui["m_flagNode"..i], widthArray[i])
        self.ui["m_teamName"..i]:setString(string.format("#%d %s", v.serverId, v.abbr)) 
    end

    local key = {
        {
            name = "mvpUserName",
            type = DragonDataLeaderboardViewCellType.player
        }, 
        {
            name = "fightAllianceAbbr",
            sid = "fightAllianceSid",
            icon = "fightAllianceIcon",
            type = DragonDataLeaderboardViewCellType.alliance
        }, 
        {
            name = "scoreAllianceAbbr",
            sid = "scoreAllianceSid",
            icon = "scoreAllianceIcon",
            type = DragonDataLeaderboardViewCellType.alliance
        }
    }
    local title = {getLang("52525624"), getLang("52525625"), getLang("52525626")}
    local cellHeight = 75
    local padding = 45
    local top = 25
    local totalHeight = cellHeight * #key + padding * (#key - 1) + top
    local height = totalHeight - cellHeight - top
    local size = self.ui.m_list:getContentSize()
    self.m_scrollView:setContentSize(cc.size(size.width, totalHeight))
    for i,v in ipairs(key) do
        local node = DragonDataLeaderboardViewCell:create(self.m_ctrl, v, dictT, title[i])
        self.m_scrollView:addChild(node)
        node:setPosition(cc.p(20, height))
        height = height - cellHeight - padding
    end
    self.m_scrollView:setContentOffset(self.m_scrollView:minContainerOffset())
end

return DragonDataLeaderboardView
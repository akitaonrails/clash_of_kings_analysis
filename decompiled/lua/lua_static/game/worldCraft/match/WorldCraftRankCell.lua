-- 世界争霸排行 cell
local WorldCraftRankCell = class("WorldCraftRankCell",
    function()
        return cc.Layer:create()
    end
)

WorldCraftRankCell.__index = WorldCraftRankCell

function WorldCraftRankCell:create(data)
    local ret = WorldCraftRankCell.new()
	Drequire("game.worldCraft.match.WorldCraftRankCell_ui"):create(ret)
	if ret:initView(data) then
		return ret
    end
    return nil
end

function WorldCraftRankCell:initView(data)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
    return true
end

function WorldCraftRankCell:refreshCell(data, idx)
    -- dump(data, "WorldCraftRankCell:refreshCell", 10)
    self.data = data
    self.idx = idx
    self.view = data.view
    self.ui.m_bg:setVisible(atoi(data.rank) <= self.ctrl.allPlayerNum)
    
    local name = data.name or ""
    if string.len(name) > 13 then
        name = string.sub(name, 0, 12)
        name = name .. "..."
    end
        
    self.ui.m_allianceNameTxt:setString(name)
    self.ui.m_rankTxt:setString(getLang("140023", CC_CMDITOA(tonumber(data.rank))))
    self.ui.m_winTxt:setString(CC_CMDITOA(tonumber(data.score)))

    if data.sid then
        self.ui.m_kingdomTxt:setString(string.format("%s: %d", getLang("138027"), data.sid))
    else
        self.ui.m_kingdomTxt:setString(getLang("138027"))
    end

    if data.u_info then
        local str = data.u_info.name
        if data.u_info.abbr and data.u_info.abbr ~= "" then
            str = "(" .. data.u_info.abbr .. ") " .. str
        end
        self.ui.m_allianceNameTxt:setString(str)
    end

    local head = data.u_info.pic or "g044"
    head = head .. ".png"
    local uid = data.u_info.pic.uid
    local picVer = data.u_info.pic.picVer
    local picfraId = data.u_info.pic.picfraId
    self.ui.m_headNode:removeAllChildren()
    local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 65)
    self.ui.m_headNode:addChild(picSpr)

end

function WorldCraftRankCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) 
    and isTouchInsideVis(self.view, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function WorldCraftRankCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end    
end

function WorldCraftRankCell:onEnter()
    
end

function WorldCraftRankCell:onExit()
    
end

return WorldCraftRankCell

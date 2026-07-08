-- 巨龙s8冠军场分组联盟cell
local DragonBattleS8ChampionAllianceCell = class("DragonBattleS8ChampionAllianceCell",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS8ChampionAllianceCell:create(info, idx)
	local view = DragonBattleS8ChampionAllianceCell.new()
    Drequire("game.dragonBattle.S8.DragonBattleS8ChampionAllianceCell_ui"):create(view)
    view:initView(info, idx)
	return view
end

function DragonBattleS8ChampionAllianceCell:initView(info, idx)
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    self.dbs8ShopCtrl = require("game.dragonBattle.S8.shop.DragonBattleS8ShopController").getInstance()
	self.ui.m_sprItem:setSpriteFrame(utils.getSafeSpriteFrame(self.dbs8ShopCtrl:getCurrenceIcon(2), "DBSE_icon_goods.png"))
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
	self:refreshCell(info, idx)
end

function DragonBattleS8ChampionAllianceCell:refreshCell(info, idx)
    local groupMemNum = self.dbs8Ctrl.allPlayerNum / self.dbs8Ctrl.groupNum
	self.info = info
	self.idx = idx
    self.ui.m_nodeAlliance:setVisible(not table.isNilOrEmpty(info.alliance))
    self.ui.m_sprPlusBg:setVisible(table.isNilOrEmpty(info.alliance) and info.showPlus)
    self.ui.m_sprFrameBg:setVisible(not table.isNilOrEmpty(info.alliance) or info.showPlus)
    CCCommonUtilsForLua:setSpriteGray(self.ui.m_sprAdd, not self.info.canAdd)
    if not table.isNilOrEmpty(info.alliance) then
        self.auid = info.alliance.allianceId
        self.aname = info.alliance.name
        local showName = self.aname
        self.dbs8Ctrl:setAllianceFlag(info.alliance.icon, self.ui.m_nodeFlag, 70)
        self.ui.m_lbl1:setString(CC_CMDITOA(atoi(info.alliance.teamProperty)))
        local len = LuaController:call("getStringLength", showName)
        if len > 8 then
            showName = CCCommonUtilsForLua:call("subStrByUtf8", showName, 0, 8)
            showName = showName.."..."
        end
        self.ui.m_lbl2:setString(string.format("(%s)%s",info.alliance.abbr,showName))
        self.ui.m_lbl3:setString(string.format("(#%s)",info.alliance.serverId))
        self.ui.m_lbl4:setString(idx)
        self.ui.m_spr9Select:setVisible(idx<=groupMemNum/2 and info.matchFin)
    end
end

function DragonBattleS8ChampionAllianceCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInside(self.ui.m_sprPlusBg, x, y) then
        return true
    end
    return false
end

function DragonBattleS8ChampionAllianceCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function DragonBattleS8ChampionAllianceCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if isTouchInsideVis(self.ui.m_sprPlusBg, x, y) and self.info.canAdd then
        if not self.dbs8Ctrl:operationAuthority() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200383"))
            return 
        end
        
        local function confirmFunc ()
            utils.requestServer( 'dragonBattle8.chooseGroup', {{"group",CCInteger:create(atoi(self.info.group))}}, nil, function ( tbl )
                -- utils.dump( tbl, 'dragonBattle8.chooseGroup,,,' , 10)
                postNotification("MsgDragonBattle8ChooseGroup")
            end )   
        end
        YesNoDialog:show(getLang('10200419', self.dbs8Ctrl:getGroupStrByIndex(atoi(self.info.group))), confirmFunc) 
    elseif (self.auid and self.aname) then
        local extTbl = {
            winNum = atoi(self.info.alliance.winTimes),
            rankNum = atoi(self.idx),
            group = self.dbs8Ctrl:getGroupStrByIndex(atoi(self.info.alliance.group)),
            itemNum = atoi(self.info.alliance.teamProperty),
        }
        
        self.dbs8Ctrl:getAllianceInfo(self.aname, self.info.alliance.serverId, self.auid, extTbl)
    end
end

function DragonBattleS8ChampionAllianceCell:onEnter( ... )

end

function DragonBattleS8ChampionAllianceCell:onExit( ... )

end

return DragonBattleS8ChampionAllianceCell
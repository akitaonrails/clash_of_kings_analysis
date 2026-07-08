-- 巨龙S10 编辑小队界面cell
local DragonBattleTeamCell = class("DragonBattleTeamCell",
    function()
        return cc.Layer:create()
    end
)

function DragonBattleTeamCell:create()
    local view = DragonBattleTeamCell.new()
    Drequire("game.dragonBattle.S10.command.DragonBattleTeamCell_ui"):create(view, 1)
    if view:initNode() then
        return view
    end
end

function DragonBattleTeamCell:initNode()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
    self.CellType = self.dbs10Ctrl.ChooseCellType
    self.teamNum = self.dbs10Ctrl.commandTeamNum
    self.allianceRank = self.dbs10Ctrl:getSelfAllianceRank()
    self.hasAuthor = self.allianceRank == 5 or (self.dbs10Ctrl.commandPermissions ~=1 and self.allianceRank == 4)
    return true
end

function DragonBattleTeamCell:refreshCell(param)
    self.param = param
    self.type = param.type
    local data = param.data
    self.index = param.index

    self.ui.m_node1:setVisible(self.type == 1)
    self.ui.m_node2:setVisible(self.type == 2)
    if self.type == 1 then
        self.ui.m_lblTitle:setString(self.dbs10Ctrl:getChooseName(1, self.index))
        self.ui.m_arrowSp1:setRotation(self.param.open and 90 or 0)
        self.ui.m_sprTeam:setSpriteFrame(self.dbs10Ctrl:getCommandTeamBgById(self.index))
    else
        if data.uid == utils.getSelfUid() then
            self.ui.m_nameTxt:setColor(cc.c3b(255, 203, 0))
            self.ui.m_powerTxt:setColor(cc.c3b(255, 203, 0))
        else
            self.ui.m_nameTxt:setColor(cc.c3b(193, 226, 231))
            self.ui.m_powerTxt:setColor(cc.c3b(193, 226, 231))
        end

        if atoi(data.commandTroopType) > 0 then
            self.ui.m_signSpr:setVisible(true)
            self.ui.m_signSpr:setSpriteFrame(self.dbs10Ctrl:getCommandRoleBgById(data.commandTroopType))
        else
            self.ui.m_signSpr:setVisible(false)
        end

        self.ui.m_powerTxt:setString(CC_ITOA_K(atoi(data.power)))
        local nameStr = data.name or ""
        if string.len(nameStr) > 20 then
            nameStr = CCCommonUtilsForLua:call("subStrByUtf8", nameStr, 0, 20)
            nameStr = nameStr .. "..."
        end
        if not string.isNilOrEmpty(data.abbr) then
            nameStr = string.format("(%s)%s", data.abbr, nameStr)
        end
        self.ui.m_nameTxt:setString(nameStr)

        local info_pic      = data.pic or ""
        local info_picVer   = tonumber(data.picVer)
        local info_uid      = data.uid or ""
        local info_picfraId = data.picfraId or ""
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 85)
        self.ui.m_icon:removeAllChildren()
        self.ui.m_icon:addChild(headIcon)
        local rankIcon = "Alliance_R" .. data.rank .. ".png"
        self.ui.m_rankSpr:setSpriteFrame(CCLoadSprite:call("loadResource", rankIcon))
    end
end

function DragonBattleTeamCell:onEnter()
    gNotifierCenter:listen("MsgDragonBattleS10SetTeam", self.clearTableNode, self)
end

function DragonBattleTeamCell:onExit()
    gNotifierCenter:ignoreScope(self)
end

function DragonBattleTeamCell:onTouchBegan(x, y)
    if self.dbs10Ctrl.isInSetTeamAni then
        return false
    end
    
    self.m_isMove = false
    self.m_touchPos = ccp(x, y)
    self:clearTableNode()
    if self.type == 1 then--touchInside(self.ui.m_bg, x, y) and 
        return true
    elseif touchInside(self.ui.m_sprMore, x, y) 
        and self.type == 2 then
            if not self.hasAuthor then
                if self.dbs10Ctrl.commandPermissions ~=1 then
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525383"), 3, 0, true)
                else
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525384"), 3, 0, true)
                end
                
                return false
            end
            local curView = PopupViewController:call("getCurrentPopupView")
            if curView and not self.m_tableNode then
                local data = {}
                for k=1, self.teamNum do
                    if k ~= self.index then
                        local tmp = {
                            pic=self.dbs10Ctrl:getCommandTeamBgById(k),
                            index=k, 
                            des=k, 
                            type=self.CellType.ChooseTeam, 
                            uid=self.param.data.uid,
                            pos = curView:convertToNodeSpace(cc.p(x, y)),
                            curTeamId = self.param.data.commandTeamId,
                        }
                        table.insert(data, tmp)
                    end
                end
                local params = {
                    type = self.CellType.ChooseTeam,
                    data = data,
                }
                self.m_tableNode = Drequire("game.dragonBattle.S10.command.DragonBattleTeamChooseTable"):create(params)
                curView:addChild(self.m_tableNode)
                local newPos = curView:convertToNodeSpace(cc.p(x, y))
                self.m_tableNode:setPosition(newPos)
                self.m_tableNode:setVisible(true)
            end
            return true
    else
        self:clearTableNode()
    end
    return false
end

function DragonBattleTeamCell:clearTableNode()
    if self.m_tableNode then
        self.m_tableNode:removeFromParent()
        self.m_tableNode=nil 
    end
end

function DragonBattleTeamCell:onTouchMoved(x, y)
end

function DragonBattleTeamCell:onTouchEnded(x, y)
end

function DragonBattleTeamCell:onClickTeam()
    if self.type == 1 then
        gNotifierCenter:trigger("MsgDragonBattleTeamCellSelected", self.index)    
    end
end

return DragonBattleTeamCell
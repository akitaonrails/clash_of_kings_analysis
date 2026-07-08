--厉兵秣马王国榜 前三名
--前三名展示
local supperClass =  Drequire("game.TenKingdoms.TenKingdoms3PlayerNode")
local TroopsTranning3PlayerNode = class("TroopsTranning3PlayerNode", supperClass)



function TroopsTranning3PlayerNode:create(rank, info, parent)
    local node = TroopsTranning3PlayerNode.new()
    Drequire("game.CommonPopup.commonRank.CommonRank3PlayerNode_ui"):create(node)
    node:initNode(rank, info, parent)
    return node
end



function TroopsTranning3PlayerNode:onClickPicBtn()
    if self:isHideKing() or not self.info then
        return
    end
    
    if self.info.config and self.info.config.rankName then
        if self.info.config.rankName == "beauty_value" then
            require("game.flower.FlowerController").getInstance():openSendView(self.info)
            return 
        end
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GeneralsPopupView"), "name")
    local uid = self.info.uid
    if uid == nil then
        uid = self.info.u_info.uid
    end
    dict:setObject(CCString:create(uid), "uid")
    LuaController:call("openPopViewInLua", dict)

    if self.info.config and self.info.config.rankName then
        if self.info.config.rankName == "knight_value" then
            require("game.flower.FlowerController").getInstance():showKnightTip()
        end
    end
end

return TroopsTranning3PlayerNode

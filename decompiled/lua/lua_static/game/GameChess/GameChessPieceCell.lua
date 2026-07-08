--对战棋选择的棋子cell

local GameChessPieceCell = class("GameChessPieceCell", cc.Node)

function GameChessPieceCell:create(chessXml,clickCallBack)
    local view = GameChessPieceCell.new(chessXml,clickCallBack)
    Drequire("game.GameChess.GameChessPieceCell_ui"):create(view, 0)
   view:initCell(chessXml,clickCallBack)
    return view
end
function GameChessPieceCell:initCell(chessXml,clickCallBack)
    self.ctrl = require("game.GameChess.GameChessController").getInstance()
    self.clickCallBack = clickCallBack
   
    self:refreshChessSkin(self.ctrl.curSkinId)
    if not chessXml then
        self.ui.m_sprPiece:setVisible(false)
        return
    end
    self.chessType = chessXml.chessType
    local sf = CCLoadSprite:call("getSF",  chessXml.icon..".png")
    self.ui.m_sprPiece:setSpriteFrame(sf)
    self.ui.m_btn:setEnabled(clickCallBack ~= nil)
end

function GameChessPieceCell:refreshChessSkin(skinId)
  
    local curSkinId = skinId or ""
    local skinData =  self.ctrl.skinData[curSkinId] or {}
    local bgPic = skinData.chessBg or "chessBg0"
    local sf = CCLoadSprite:call("getSF",  bgPic..".png" )
    self.ui.m_sprBg:setSpriteFrame(sf)

    if self.clickCallBack then
        local choosebgPic = skinData.chessChooseBg or "chessBgChoose0"
        local sf = CCLoadSprite:call("getSF",  choosebgPic..".png" )
        self.ui.m_sprSelect:setSpriteFrame(sf)
    end
end

function GameChessPieceCell:onClickButton()
     self.ui.m_sprSelect:setVisible(true)
     if self.clickCallBack then
        self.clickCallBack(self.chessType)
     end
end

function GameChessPieceCell:setSelect(isVisible)
     self.ui.m_sprSelect:setVisible(isVisible)
end

function GameChessPieceCell:onEnter()
    
end

function GameChessPieceCell:onExit()
    
end

function GameChessPieceCell:setState()

end

return GameChessPieceCell

-- @Author:fenghaibin 
-- @Date: 2021-02-25
-- @Description: 幸运抽奖 幸运码node

local LuckyDrawSkinNode = class("LuckyDrawSkinNode", function()
    return cc.Layer:create() 
end)

function LuckyDrawSkinNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"LuckyDrawSkinNode.ccbi",0,nil,true,nil)
    self.ui.m_hightNode:setVisible(false)
end

function LuckyDrawSkinNode:refresh(param)
    local isWinning = param.isWinning
    local labelText = param.labelText

    local txtColor = isWinning and cc.c3b(206, 124, 68) or cc.c3b(236, 220, 170)
    self.ui.m_myKeyTxt:setColor(txtColor)
    self.ui.m_myKeyTxt:setString(labelText)
    if isWinning then
        self.ui.m_myKeyTxt:enableShadow(cc.c3b(0,0,0), cc.size(0,-2), 1)
    end
    self.ui.m_hightNode:setVisible(isWinning)
end

return LuckyDrawSkinNode
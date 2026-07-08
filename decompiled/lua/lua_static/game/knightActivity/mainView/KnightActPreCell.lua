local KnightActPreCell = class("KnightActPreCell",function (  )
    return CCTableViewCell:new()
end)

local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

function KnightActPreCell:ctor( )
    utils.getExtendClass( "Template_ui" ):create(self,"KnightActPreCell.ccbi",0,viewSize,true,{})
end

function KnightActPreCell:refreshCell(info, idx)
    self:setLocalZOrder(100-idx)
    self.ui.m_passNode:setVisible(false)
    self.ui.m_unOpenNode:setVisible(false)
    self.ui.m_openNode:setVisible(false)
    self.ui.m_comingNode:setVisible(false)
    self.ui.m_scoreNode:setVisible(false)
    self.ui.m_underNode:setVisible(false)
    self.ui.m_tipsLbl:setString(getLang("681926"))
    -- dump(info,"hxq info is ")
    if info.state == KnightActConstData.ActState.NotOpen then
        self.ui.m_comingNode:setVisible(idx==0)
        self.ui.m_unOpenNode:setVisible(true)
        self.ui.m_nameLbl1:setString(getLang(info.name))
    else
        self.ui.m_openNode:setVisible(true)
        self.ui.m_nameLbl2:setString(getLang(info.name))
        if info.score then
            self.ui.m_scoreNode:setVisible(true)
            self.ui.m_scoreLbl:setString(info.score)
            self.ui.m_passNode:setVisible(true)
        end
        --晋升状态 0正在考核中 1 成功 2 失败 只有在考核期才有
        if info.upgrade_state then
            self.ui.m_underNode:setVisible(true)
            --681927=进行中
            if info.upgrade_state == "0" then
                self.ui.m_underLbl:setString(getLang("681927"))
                self.ui.m_underLbl:setColor(cc.c3b(132,233,170))
            elseif info.upgrade_state == "1" then
                self.ui.m_underLbl:setString(getLang("681930"))
                self.ui.m_underLbl:setColor(cc.c3b(132,233,170))
            else
                self.ui.m_underLbl:setString(getLang("681931"))
            end
        else
            self.ui.m_scoreNode:setPositionY(-10)
        end

        if not info.open then
            self.ui.m_underNode:setPositionY(0)
            self.ui.m_underNode:setVisible(true)
            self.ui.m_underLbl:setString(getLang("624027"))--624027=尚未开始
        end

        if info.isCur then
            self.ui.m_comingNode:setVisible(true)
            self.ui.m_tipsLbl:setString(getLang("681927"))
        end
        
    end
end

return KnightActPreCell
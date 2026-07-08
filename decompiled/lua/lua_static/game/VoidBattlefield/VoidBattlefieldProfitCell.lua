local VoidBattlefieldProfitCell = class("VoidBattlefieldProfitCell", cc.TableViewCell)

function VoidBattlefieldProfitCell:create()
    local cell = VoidBattlefieldProfitCell.new()
    Drequire("game.VoidBattlefield.VoidBattlefieldProfitCell_ui"):create(cell, 0)
    return cell
end

function VoidBattlefieldProfitCell:refreshCell(info, idx)
    self.info = info
    self.idx = idx

    if self.info.showType == 1 then 
        self.ui.m_profitNode:setVisible(true)
        self.ui.m_desNode:setVisible(false)
        self.ui.m_titleLabel1:setString(_lang(info.info.name))
        if self.info.info and self.info.info.effectvalue and tonumber(self.info.info.effectvalue) > 0 then --已激活
            self.ui.m_titleLabel2:setString(_lang("4514107"))
            self.ui.m_titleLabel2:setColor(cc.c3b(237,213,56))
            self.ui.m_titleLabel3:setString(_lang_1(info.info.desc, self.info.info.effectvalue))
            self.ui.m_titleLabel3:setColor(cc.c3b(184,172,132))
        else 
            self.ui.m_titleLabel2:setString(_lang("4514108"))
            self.ui.m_titleLabel2:setColor(cc.c3b(255,35,35))
            self.ui.m_titleLabel3:setString(_lang("4514106") .. ":" .. _lang(self.info.info.act_desc))
            self.ui.m_titleLabel3:setColor(cc.c3b(255,35,35))
        end

        -- 图标
        local strPic = self.info.info.pic .. ".png"
        local frameIcon = CCLoadSprite:call("loadResource", strPic)
        self.ui.m_sprIcon:setScale(0.8)
        self.ui.m_sprIcon:setSpriteFrame(frameIcon)
    
        if self.info.open then
            self.ui.m_arrowSp:setRotation(90)
        else
            self.ui.m_arrowSp:setRotation(0)
        end
    else 
        self.ui.m_profitNode:setVisible(false)
        self.ui.m_desNode:setVisible(true)
        if  self.info.destype == "1" then -- 起义次数从1开始
            self.ui.m_desLabel1:setString(_lang_1("4514111", tostring(self.info.count + 1)))
        elseif self.info.destype == "2" then -- 拥有附属国从0开始
            if self.info.count == 0 then
                self.ui.m_desLabel1:setString(_lang("4514123")) -- 独立王国
            else 
                self.ui.m_desLabel1:setString(_lang_1("4514117", tostring(self.info.count)))
            end
        else 
        end
        
        self.ui.m_desLabel2:setString(_lang_1(self.info.desc, tostring(self.info.totalvalue)))
    end
end

return VoidBattlefieldProfitCell
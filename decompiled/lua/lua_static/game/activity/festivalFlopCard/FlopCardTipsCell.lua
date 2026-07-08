local FestivalFlopCardController = require("game.activity.festivalFlopCard.FestivalFlopCardController")

local FlopCardTipsCell = class("FlopCardTipsCell", function()
    return cc.Layer:create()
end)

function FlopCardTipsCell:create(idx)
    local ret = FlopCardTipsCell.new()
    Drequire("game.activity.festivalFlopCard.FlopCardTipsCell_ui"):create(ret, 0)
    return ret
end

function FlopCardTipsCell:_cvtInfo( info )
    for i,v in ipairs(info) do
        v.type = v.is_rate == '2' and tostring(RewardTypeConfig.R_EQUIP) or tostring(RewardTypeConfig.R_GOODS)
        v.value = {
            id = v.goodsId,
            num = '0'--v.display
        }
    end
end

function FlopCardTipsCell:isOptimizationV1(  )
    return FestivalFlopCardController:isOptimizationV1()
    -- return false
end

function FlopCardTipsCell:refreshCell(info, idx)
    if self:isOptimizationV1() then
        self.ui.cell_root:setVisible(false)

        self.ui.m_cell_root2:removeAllChildren()

        self:_cvtInfo(info)
        local n1 = utils.getMultiRewardNode(info,{540,"icon_kuang.png",
                86,116,1,{cc.c3b(255, 255, 255),18} , 6})
        self.ui.m_cell_root2:addChild(n1)
        n1:setBounceable(false)

        local ac = n1:getChildren()[1]:getChildren()
        for i,v in ipairs(ac) do
            local  proxy = cc.CCBProxy:create()
            local ccbiURL = ""
            ccbiURL = "ccbi/FlopNewFlag.ccbi"
            local nodeccb = CCBReaderLoad(ccbiURL, proxy, v)
            v:addChild(nodeccb,100)
            nodeccb:setPosition(cc.p(-21,21))
            local tInfo = info[i]
            if tInfo.new and tonumber(tInfo.new) == 1 then
                nodeccb:getChildByTag(1):setVisible(true)
                nodeccb:getChildByTag(1):getChildByTag(101):setString("new")
            else
                nodeccb:getChildByTag(1):setVisible(false)
            end
        end
    else
        if tonumber(info.goodsId) > 0 and tonumber(info.goodsId) <= 100 then
            self.ui.txt_multy:setString("x" .. info.goodsId)
            self.ui.img_bg:setSpriteFrame(CCLoadSprite:call("loadResource", "tool_6.png"))
            self.ui.txt_multy:setVisible(true)
            self.ui.img_icon:setVisible(false)
            self.ui.m_labelWuPin:setString(getLang("9200657"))
        else
            self.ui.img_icon:setVisible(true)
            self.ui.txt_multy:setVisible(false)
            local pic = CCCommonUtilsForLua:call("getIcon", info.goodsId)
            self.ui.img_icon:setSpriteFrame(CCLoadSprite:call("loadResource", pic))

            local name = CCCommonUtilsForLua:call("getNameById", info.goodsId)
            self.ui.m_labelWuPin:setString(name)

            local color = math.tonumber(CCCommonUtilsForLua:call("getPropById", info.goodsId, "color"))
            local bgPicName = CCCommonUtilsForLua:call("getToolBgByColor", color)
            self.ui.img_bg:setSpriteFrame(CCLoadSprite:call("loadResource", bgPicName))

        end

        --是否新增
        if info.new and tonumber(info.new) == 1 then
            self.ui.m_newNode1:setVisible(true)
            self.ui.m_salePercent:setString("new")
        else
            self.ui.m_newNode1:setVisible(false)
        end
    end
end

function FlopCardTipsCell:onEnter(  )
    
end

function FlopCardTipsCell:onExit(  )
    
end

return FlopCardTipsCell

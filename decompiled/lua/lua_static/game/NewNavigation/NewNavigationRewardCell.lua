--码头航海贸易 奖励选择cell
local NewNavigationRewardCell = class('NewNavigationRewardCell', cc.TableViewCell)
local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()

function NewNavigationRewardCell:create(shipInfo)
    local cell = NewNavigationRewardCell.new()
    Drequire("game.NewNavigation.NewNavigationRewardCell_ui"):create(cell, 0)
    return cell
end
function NewNavigationRewardCell:refreshCell(info, idx)
    self.m_info = info
    local itemId = info.itemId
    local itemCount = info.itemCount
    local costTime = info.itemCostTime

    self:createItem(self.ui.m_nodeIcon, self.m_info, itemCount)
    local itemInfo = ToolController:call("getToolInfoForLua",tonumber(itemId)) 
    if itemInfo then
        self.ui.m_lblName:setString(itemInfo:call("getName"))
    end
   
    costTime = format_time(tonumber(costTime))
    --self.m_lblTime:setString(getLang('52226951')..format_time(costTime)) --52226951=贸易时间:
    self:setTimeTxt(costTime)
    local isSel = info.isSelect
    self.ui.m_btnSelect:setVisible(not isSel)
    self.ui.m_nodeSel:setVisible(isSel)
    local mainCityLv = FunBuildController:call("getMainCityLv")
    
    self.ui.m_btnSelect:setVisible(mainCityLv >= tonumber(info.level))
    
    self.ui.m_pLabelLcokDes:setString(getLang("52666131",info.level))
    self.ui.m_pLabelLcokDes:setVisible(not (mainCityLv >= tonumber(info.level)))
end
function NewNavigationRewardCell:setTimeTxt(costTime)
    --52226951=贸易时间:
    local textFomat1 = "<s 18><c c9c9c9ff>"
    local textFomat2 = "<c f8b71cff>"
    local tempLb = cc.Label:createWithSystemFont(textFomat1..getLang("52226951")..costTime, "Helvetica", 18)
    local width = math.min(tempLb:getContentSize().width,350)
    local text = textFomat1..getLang("52226951")..textFomat2..costTime
    local contentLabel = IFHyperlinkText:call("create",text,cc.size(width,0), false, false)
    contentLabel:setAnchorPoint(ccp(0, 0.5))
    contentLabel:setPosition(0, 0)
    self.ui.m_nodeTime:removeAllChildren()
    self.ui.m_nodeTime:addChild(contentLabel)
end


function NewNavigationRewardCell:makeGoodsIcon( goodsId,num,goods_type,ui_cfg,otherParams )
    assert(goodsId)
    ui_cfg = ui_cfg or {"icon_kuang.png",
        94,1,{cc.c3b(65, 183, 40),18} }
    local i_res,i_size,ts,label_cfg = unpack(ui_cfg)

    i_res = i_res or "icon_kuang.png"
    local i_defaultRes = "icon_kuang.png"
    i_size = i_size or 94
    ts = ts or 1

    local fc,fs
    if label_cfg then
        fc,fs = unpack(label_cfg)
    end

    local iconNode = cc.Node:create()

    local sprNode = cc.Node:create()
    iconNode:addChild(sprNode,1)

    iconNode.m_sprNode = sprNode

    iconNode:setScale(ts)

    local icong_bg = utils.getSafeSprite(i_res,i_defaultRes)
    local icong_bg_size = icong_bg:getContentSize()
    iconNode:addChild(icong_bg)
    local i_scale = (i_size + 15) / icong_bg_size.width
    icong_bg:setScale(i_scale)
    iconNode.m_icong_bg = icong_bg
    -- icong_bg:setPosition(cc.p(-icong_bg_size.width/2,-icong_bg_size.height/2))

    local t_name = nil
    if fc and fs then
        t_name = cc.LabelTTF:create()
        t_name:setColor(fc)
        t_name:setFontSize(fs)
        t_name:setPosition(cc.p(i_size/2,-i_size/2))
        t_name:setAnchorPoint(cc.p(1,0))

        iconNode.m_nameTxt = t_name
        iconNode:addChild(t_name,2)
    end

   
     local   v = {
             type = goods_type or "7",
             itemId = goodsId,
             num = num or "1",
             txtBg = true
        }
 
    LibaoCommonFunc.createItemInfoShow(v, sprNode, i_size, nil, t_name, nil, true, nil, otherParams)
    return iconNode
end

function NewNavigationRewardCell:createItem(node, itemInfo, count)
    node:removeAllChildren()
    if string.isNilOrEmpty(itemInfo) then
        return
    end
   
    local goods_icon = self:makeGoodsIcon(itemInfo.itemId,tonumber(count),tonumber(itemInfo.itemType) ,{"blankFrame.png",
        64,1,{cc.c3b(255, 255, 255),15} })
    node:addChild(goods_icon)
    local lbbg = CCLoadSprite:createSprite("W_tongyongjianbian01.png")
    goods_icon:addChild(lbbg,1)
    lbbg:setAnchorPoint(1,0)
    lbbg:setPosition(ccp(32,-32))
    lbbg:setColor(ccc3(0,0,0))
    lbbg:setFlipX(true)
    lbbg:setScale(1,0.9)
end

function NewNavigationRewardCell:onClickSelect()
    NewNavigationCtl:getEvent('MSG_SEATRADE_SELECT'):emit(self.m_info)
end

return NewNavigationRewardCell
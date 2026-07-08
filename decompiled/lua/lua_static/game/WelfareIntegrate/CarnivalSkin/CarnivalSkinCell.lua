-- @Author:fenghaibin 
-- @Date: 2021-09-09
-- @Description: 狂欢皮肤解锁 主页面sCell
local CarnivalSkinCell = class("CarnivalSkinCell", cc.TableViewCell)

function CarnivalSkinCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"CarnivalSkinCell.ccbi",0,viewSize,true,
    {'onClickGet'})
end

function CarnivalSkinCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.CarnivalSkin.CarnivalSkinMgr").getInstance()
    end
    return self.m_mgrIns
end

function CarnivalSkinCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self.ui.m_bottomSpr1:setVisible(math.mod(idx,2)==0)
    self.ui.m_bottomSpr2:setVisible(math.mod(idx,2)~=0)
    self.ui.m_nodeIcon:removeAllChildren()
    local rwd_data = self:getMgrIns():getRewards(info.skinRwd.rewardId)
    self:setIcon(rwd_data.data[1].value.id, self.ui.m_nodeIcon, 135)
    local btnStr = getLang('52246944')
    local rwdSkin = self:getMgrIns():getInSelectReward()
    if not table.isNilOrEmpty(rwdSkin) or info.skinRwd.isGot == 1 then
        btnStr = getLang('52246952')
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, btnStr)
    
    local desTxt = info.skinRwd.isGot == 1 and getLang('4249121') or getLang('5530085')
    self.ui.m_gotText:setString(desTxt)  -- 4249121=已领取
    utils.attachBgToLabel(self.ui.m_gotText)
    self.ui.m_gotNode:setVisible(info.skinRwd.isGot == 1 or info.skinRwd.isSelect == 1)
    self.ui.m_nodeOrigin:setVisible(not self.ui.m_gotNode:isVisible())
    self.ui.m_originPrice:setString(string.format("x%d", info.skinRwd.originNum))

    local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", "36012095", "icon")
    self.ui.m_sprItem:setSpriteFrame(CCLoadSprite:call("getSF",  pic..".png") )
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprItem, 40, true)
end

function CarnivalSkinCell:setIcon( itemId, _node, icon_size )
    local goods_icon = utils.makeGoodsIcon(itemId,'1',nil,{"icon_kuang.png",
    icon_size,1,{cc.c3b(255, 255, 255),14} })
    goods_icon.m_icong_bg:setVisible( false )
    goods_icon.m_nameTxt:setVisible( false )
	local tb = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
	if tb then
		tb:setVisible( false )
	end
    _node:removeAllChildren()
    _node:addChild(goods_icon)
end

function CarnivalSkinCell:onClickGet()
    if self.m_info and self.m_info.parentIns then
        self.m_info.parentIns:clickGetSkin(self.m_idx)
    end
end

return CarnivalSkinCell
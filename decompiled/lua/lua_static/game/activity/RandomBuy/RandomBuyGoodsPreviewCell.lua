-- @Author: tangwen
-- @Desc:   随选商品预览cell
-- @Note:   None
local RandomBuyGoodsPreviewCell = class("RandomBuyGoodsPreviewCell", cc.TableViewCell)

function RandomBuyGoodsPreviewCell:ctor()
    local viewSize = nil
    -- utils.getExtendClass( "Template_ui" ):create(self,"RandomBuyPoolPreviewCell.ccbi",0,viewSize,true,{"clickHandler"})
    self:setContentSize( cc.size(536,113) )

    self:initView()
end

function RandomBuyGoodsPreviewCell:initView()
    return true
end

function RandomBuyGoodsPreviewCell:refreshCell( info,idx )
	if self.m_multi_rwd then
		self.m_multi_rwd:removeFromParent( true )
		self.m_multi_rwd = nil
	end

	local reward_info = {}
	for _,v in ipairs(info) do
		local num_is_one = v.itemNum == '1'
		table.insert(reward_info,{
            type = "7",
            value = {
                id = v.itemId,
                num = num_is_one and '0' or v.itemNum
            }
        })
	end
	

	local tn = utils.getMultiRewardNode(reward_info,{536,"icon_kuang.png",
        94,120,1,{cc.c3b(255, 255, 255),18} })

	self.m_multi_rwd = tn
	self:addChild(tn)
	tn:setPositionX( 33 )
	tn:setBounceable(false)

	for i,v in ipairs(tn:getChildren(  )[1]:getChildren(  )) do
		if v.m_nameTxt then
			utils.attachBgToLabel( v.m_nameTxt ,'BG_danse01.png')
		end
		local xml_data = self:getMgrIns():getLocalData(info[i].targetId)
		local has_flag = xml_data and xml_data.flash == '1'
		self:setParticle(has_flag,v)
	end
end

function RandomBuyGoodsPreviewCell:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.activity.RandomBuy.RandomBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function RandomBuyGoodsPreviewCell:setParticle(has_flag,iconNode)
	local parNode = iconNode.m_parNode
	if has_flag then
		if not parNode then
			local parRoot = iconNode
			parNode = utils.loadCCB( parRoot,'ccbi/RandomBuyGlowFrame.ccbi' )
			iconNode.m_parNode = parNode
		end

		parNode:setVisible( true )
	else
		if parNode then
			parNode:setVisible( false )
		end
	end
end


return RandomBuyGoodsPreviewCell
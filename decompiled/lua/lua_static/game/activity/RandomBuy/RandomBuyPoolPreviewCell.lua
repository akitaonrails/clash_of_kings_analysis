-- @Author: tangwen
-- @Desc:   随选奖池预览cell
-- @Note:   None
local RandomBuyPoolPreviewCell = class("RandomBuyPoolPreviewCell", cc.TableViewCell)

function RandomBuyPoolPreviewCell:ctor()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"RandomBuyPoolPreviewCell.ccbi",0,viewSize,true,{"clickHandler"})
    self:initView()
end

function RandomBuyPoolPreviewCell:initView()

    return true
end

function RandomBuyPoolPreviewCell:refreshCell( info,idx )
	if self.m_headIcon then
		self.m_headIcon:removeFromParent( true )
		self.m_headIcon = nil
	end

	self.m_headIcon = utils.makeGoodsIcon( info.itemId,info.itemNum,nil,{"icon_kuang.png",
        94,1,{cc.c3b(255, 255, 255),18} } )
	self.ui.m_iconSpNode:addChild(self.m_headIcon)
	utils.attachBgToLabel( self.m_headIcon.m_nameTxt ,'BG_danse01.png')

	self.ui.m_totalTxt:setString( getLang( '9461299', info.allRefreshTimes)  )
	self.ui.m_leftTxt:setString( getLang( '9461300', info.canRefreshTimes)  )

	local xml_data = self:getMgrIns():getLocalData(info.targetId)
	local has_flag = xml_data and xml_data.flash == '1'
	self:setParticle(has_flag)
end

function RandomBuyPoolPreviewCell:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.activity.RandomBuy.RandomBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function RandomBuyPoolPreviewCell:setParticle(has_flag)
	local parNode = self.m_parNode
	if has_flag then
		if not parNode then
			local parRoot = self.ui.m_iconParNode
			parNode = utils.loadCCB( parRoot,'ccbi/RandomBuyGlowFrame.ccbi' )
			self.m_parNode = parNode
		end

		parNode:setVisible( true )
	else
		if parNode then
			parNode:setVisible( false )
		end
	end
end


return RandomBuyPoolPreviewCell
-- @Author: tangwen
-- @Desc:   钻石拼多多 cell
-- @Note:   None
local LibaoGroupBuyViewCell = class("LibaoGroupBuyViewCell", cc.TableViewCell)

function LibaoGroupBuyViewCell:ctor()
    utils.loadCCB( self, "ccbi/LibaoGroupBuyViewCell.ccbi" )
    self:initView()
end

function LibaoGroupBuyViewCell:initView()
	local tClass = Drequire("game.LiBao.GroupBuy.LibaoGroupBuySlot")
	self.m_slotArr = {}
	for i=1,3 do
		local tn = tClass:create()
		self["m_slot"..i]:addChild(tn)
		tn.m_index = i
		table.insert(self.m_slotArr,tn)
	end

	CCCommonUtilsForLua:setButtonTitle(self.m_okButton, getLang('9900333'))
end

function LibaoGroupBuyViewCell:refreshCell( info,idx )
	self.m_info = info
	local membersArray = info.membersArray
	local self_uid = utils.getSelfUid(  )
	local canJoin = not string.find(info.memberIds,self_uid)
	for i,v in ipairs(self.m_slotArr) do
		v:setData(membersArray[i],canJoin)
	end

	self.m_okButton:setVisible(info.status == '0')
	local avalible = info.status == '0'
	local ava_arr = {self.m_okButton,self.m_curNum,self.m_curIcon}
	for _,v in ipairs(ava_arr) do
		v:setVisible(avalible)
	end
	self.m_okButton.m_canJoin = canJoin

	local group_ok = #membersArray == 3
	if group_ok then
		local cdComp = self.m_cdComp
		if cdComp then
			cdComp:stop()
		end
		self.m_leftTime:setString(getLang('9900338'))
	else
		self:getCdComp():reset(self:getMgrIns():getEndTime())
	end
	
	local item_data = self:getMgrIns():getItemData(info.itemId)
	if item_data then
		local item_cp = utils.getExtendClass( 'currencyComponent', true ):create()
		item_cp:setCurrency(item_data.currType,item_data.currId)
		self.m_curIcon:setSpriteFrame(utils.getSafeSpriteFrame( item_cp:getIcon(), 'blankFrame.png' ))
		self.m_curNum:setString(utils.splitNum( item_data.currNum ))
	end
end

function LibaoGroupBuyViewCell:getCdComp(  )
	local cdComp = self.m_cdComp
	if not cdComp then
	    cdComp = utils.attachCDForLabel( self.m_leftTime, 0xffff, {{func=handler(self,self.onLeftTimeEnd)}}, nil, nil, '9900332' )
	    self.m_cdComp = cdComp
	end
	return cdComp
end

function LibaoGroupBuyViewCell:onLeftTimeEnd(  )
	
end

function LibaoGroupBuyViewCell:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
	    mgrIns = require("game.LiBao.GroupBuy.LibaoGroupBuyMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function LibaoGroupBuyViewCell:onOkButtonClick( pSender )
	if not pSender.m_canJoin then
		return
	end

	if utils.delayClickBtn( pSender, 1 ) then
		return
	end

	local cur_libao = self:getMgrIns():getItemData(self.m_info.itemId)
	local currency = utils.getExtendClass('currencyComponent'):create(nil,cur_libao.currType,cur_libao.currId)
    if not currency:hasEnoughCurrency(tonumber(cur_libao.currNum)) then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang('102198') or "")
		
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
		PopupViewController:call("addPopupView", view)

        return
    end

	local cb = function (  )
        self:getMgrIns():requestJoinGroup(self.m_info.createTime)
    end
    
    local y_view = utils.getExtendClass("cusYesNoDialog",true).create(getLang("107527"),
    getLang("9900341",cur_libao.currNum),cb,{
        {order=2,title=getLang("9900329")},
        {order=1,title=getLang("9900241")}
    })
	PopupViewController:addPopupView(y_view)
	

	


end

return LibaoGroupBuyViewCell
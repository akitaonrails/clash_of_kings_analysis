local integrateWeekReturnViewCell = class('integrateWeekReturnViewCell', cc.TableViewCell)

function integrateWeekReturnViewCell:ctor()
    local viewSize = nil
    utils.getExtendClass( 'Template_ui' ):create(self,'integrateWeekReturnViewCell.ccbi',0,viewSize,true,{'onClickGetBtn'})
    self:initView()
end

function integrateWeekReturnViewCell:onEnter()
end

function integrateWeekReturnViewCell:onExit()
end

function integrateWeekReturnViewCell:initView()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang('681654'))
end

function integrateWeekReturnViewCell:refreshCell( info,idx )
    self.m_info = info
    local multi_node = self.m_multi_node
    if multi_node then
        multi_node:removeFromParent(true)
        multi_node = nil
        self.m_multi_node = nil
    end

    -- m_mwRoot
    multi_node = utils.getMultiRewardNode(info.reward_data,{420,"icon_kuang.png",
    74,90,1,{cc.c3b(255, 255, 255),18} })
    self.ui.m_mwRoot:addChild(multi_node)
    self.m_multi_node = multi_node

    self.ui.m_titleLabel:setString(getLang('176058',info.targetNum))

    self.ui.m_numLabel:setString(getLang('133266',info.process,info.targetNum))
    self:setBtn()
end

function integrateWeekReturnViewCell:setBtn(  )
    local info = self.m_info
    repeat
        self.ui.m_getBtn.m_toReward = nil
        local had_reward = info.rewarded == '1'
        if had_reward then
            self.ui.m_getBtn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang('140238'))
            break
        end

        local can_reward = tonumber(info.targetNum) <= tonumber(info.process)
        if not can_reward then
            self.ui.m_getBtn:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang('681654'))
            break
        end

        if not had_reward then
            self.ui.m_getBtn:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang('138029'))
            self.ui.m_getBtn.m_toReward = true
            break
        end

        
    until true
end

function integrateWeekReturnViewCell:onClickGetBtn( pSender )
    if utils.delayClickBtn(pSender,1) then
        return
    end
    if pSender.m_toReward then
        utils.requestServer('weeklypurchase.reward',{{"taskId",CCString:create(self.m_info.taskId)}},nil,function ( tbl )
            createTableFlyReward(tbl.rewardArray)
            self.m_info.rewarded = '1'
            self:setBtn()
            require("game.WelfareIntegrate.integrateWeekReturn.integrateWeekReturnMgr").getInstance():tryUpdateTipCount()
        end)
    else
        PopupViewController:call("removeAllPopupView")

        local view = Drequire("game.LiBao.LibaoTabGroupView_New").create()
		PopupViewController:addPopupInView(view)
    end
end

return integrateWeekReturnViewCell
-- @Author: tangwen
-- @Date:   2019-11-19 16:19:45
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-02-05 16:25:34

local superClass = require("game.CommonPopup.UiCompoentIcon")
local integrateSkinActIcon = class("integrateSkinActIcon",superClass)

function integrateSkinActIcon.create(iconSize, contentSize)
    local view = integrateSkinActIcon.new()
    view.m_group_name = "default"
    if view:initView(iconSize, contentSize) then
        return view
    end
end

function integrateSkinActIcon.getEvent()
    local iconEv = integrateSkinActIcon.m_iconEv
    if not iconEv then
        iconEv = utils.getEventClass(  ):create()
        integrateSkinActIcon.m_iconEv = iconEv
    end
    return iconEv
end

function integrateSkinActIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self.v_isOpen = false

    self.m_touchBtn = utils.makeControlBtn( {"blankFrame.png",iconSize}, handler(self,self.onBtnClick) )
    self:addChild(self.m_touchBtn)
    self.m_touchBtn:setPosition( cc.p(iconSize.width/2,iconSize.height/2) )

    

    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
	bg:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5))
    self:addChild(bg)

    local icon = self:getMgrIns():getEntryIcon()
    icon:setScale(0.8)
    icon:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5 + 4))
    self:addChild(icon)

    for i = 0, 2 do
		local resName = string.format("QueueGlow_%d", i)
		local particle = ParticleController:call("createParticle", resName)
		if particle then
			particle:setPosition(ccp(self.m_iconSize.width * 0.5, self.m_iconSize.height * 0.5)) 
			self:addChild(particle)
		end
	end

    -- local t_name = cc.LabelTTF:create(self:getMgrIns():getObjName(), "Helvetica", 16)
    -- t_name:setPosition(cc.p(iconSize.width/2, 2))
    -- t_name:setAnchorPoint( cc.p(0.5,0) )
    -- self:addChild(t_name,2)
    -- self.m_name_label = t_name

    -- self.m_cd_bg = utils.attachBgToLabel( t_name,nil,nil,0 )

	self:refreshUI()
	return true
end

function integrateSkinActIcon:getMgrIns(  )
	local mgrIns = self.m_mgrIns
    if not mgrIns then
	    mgrIns = require("game.WelfareIntegrate.integrateSkinAct.integrateSkinActMgr").getInstance()
	    self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function integrateSkinActIcon:refreshUI()
	self:setVisible(true)

end

function integrateSkinActIcon:touchEvent()
	-- self:getMgrIns():showPushView(self.m_group_name)
end

function integrateSkinActIcon:onBtnClick( sender )
    self:getMgrIns():showPopView()
end

function integrateSkinActIcon:onSceneChanged(sceneId)
	self.v_isOpen = FunOpenController:isOpen(FUN_ICON_UI_Gift)
	if self.v_isOpen and self:isVisible() == false then
		self:refreshUI()
	end
end




-- only first create icon will handle this event
function integrateSkinActIcon:onIconEvent( tbl )
	repeat
        if table.isNilOrEmpty( tbl ) or table.isNilOrEmpty( tbl.icon_cfg ) then
            break
        end

        if string.isNilOrEmpty(tbl.eventType) and tbl.icon_cfg.iconType ~= 6 then
            break
        end

        if string.isNilOrEmpty(tbl.icon_cfg.group_name) then
            break
        end

        if tbl.eventType == "create" then
            if not table.isNilOrEmpty( tbl.icon_cfg ) and not self:findIcon(tbl.icon_cfg) then
                local jumpOutNode = self:getJumpoutNode()
                self:addChild(jumpOutNode)
                jumpOutNode:setVisible( false )
                -- insert first libao icon
                if table.isNilOrEmpty( jumpOutNode:getNodesArr() ) then
                    jumpOutNode:addNode(self:makeIcon(self.m_fileData))
                    self.m_toggleUis[2] = {jumpOutNode}
                end
                

                local tView = self:makeIcon(tbl.icon_cfg)
                if tView then
                    jumpOutNode:addNode(tView)

                    table.insert(self.m_fileDataArr,tView.m_fileData)

                end

                -- create close flag
                local cf = self:createCloseFlag()
                cf:setVisible( #jumpOutNode:getNodesArr() > 1 )

                if not self.m_hadlistenRemoveIcon then
                    self.m_hadlistenRemoveIcon = true
                    integrateSkinActIcon.getEvent():add(self.handleRemoveIcon,self)
                end
            end
            break
        end
    until true
end


function integrateSkinActIcon:onCleanup(  )
	if self.m_hadListen then
		UiCompoentControoller.getIconEvent():remove(self.onIconEvent,self)
	end
end

return integrateSkinActIcon
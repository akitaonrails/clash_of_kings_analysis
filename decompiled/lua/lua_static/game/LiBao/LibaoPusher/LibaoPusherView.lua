-- @Author: tangwen
-- @Date:   2019-11-19 16:19:45
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-03-06 15:58:17

local LibaoPusherView = class("LibaoPusherView",PopupBaseView)

function LibaoPusherView:ctor( libaoIds,from,group_name )
	self:init(true,0)

	local res_ok = CCLoadSprite:call("loadDynamicResourceByName", "LibaoPusherFun_face")

	self.m_from = from
	self.m_group_name = group_name or "default"
	utils.loadCCB(self,"ccbi/LibaoPusherView.ccbi")
	LogController:postEventLog("LogActivityEntrance", {actId = 'LibaoPusher', pos = from == "fromIcon" and 2 or 1 , TIME = getTimeStamp()})

    local ts = self.m_ccbNode:getContentSize()
    local dy = ts.height - self.m_topFlag:getPositionY()

    self.m_offy = -90
    self.m_ccbNode:setPosition(cc.p(-ts.width/2,-ts.height/2 - dy + self.m_offy))

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.m_ccbNode:setScale(2)
        self.m_ccbNode:setPositionY(self.m_ccbNode:getPositionY(  ) - 1220)
    end

	local libaoPart = self:getLibaoPart(libaoIds)
	local off_y = 0
	if libaoPart then
		local libaoSize = libaoPart.m_ccbNode:getContentSize()
		local frameSize = self.m_infoList2:getContentSize()

		libaoPart:setTouchEnabled( false )

		local dy = 1
		if libaoSize.height > 1139 then
			local delta_y = libaoSize.height - 1139
			if delta_y > 50 and res_ok then
				off_y = delta_y
			else
				dy = 1139/libaoSize.height
			end
		end

		local sy = utils.getIpadLayerSize1().height / libaoSize.height
		local t_scale = frameSize.width / libaoSize.width
		local t_scale_y = (frameSize.height - 60/dy) / (utils.getIpadLayerSize1().height)
		libaoPart:setScaleX(t_scale)

		libaoPart:setScaleY(t_scale_y*dy)
		self.m_infoList2:addChild(libaoPart)
	end
	self.m_libaoPart = libaoPart

	self.m_closeBtn:addHandleOfControlEvent(function ( pSender,event_type )
		self:closeSelf()
	end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

	self:createHeaderAnima()
	self:offsetLibaoY(-off_y)

    self:createLineLight(off_y)
    self:createParticle()
    self:setCloseBtn()
    self:hideOuterFrame(off_y)

    registerNodeEventHandler(self)
	registerTouchHandler(self)
	self:getMgrIns():getAfterBuyEvent():add(self.tryCloseSelf,self)
	self:getMgrIns():getCloseViewEvent():add(self.closeSelf,self)

	self:getMgrIns():tryRecordLibaoId(libaoIds)

	
end

function LibaoPusherView:offsetLibaoY( off_y )
	local pn = self.m_libaoPart.m_infoList
	local oy = pn.m_originY
	if not oy then
		oy = pn:getPositionY()
		pn.m_originY = oy
	end

	pn:setPositionY( oy + off_y )
end

function LibaoPusherView:hideOuterFrame( off_y )
	off_y = off_y or 0
	if not utils.isSpineResReady( 'LibaoPusherUIAnima_face_light' ) then
		return
	end

	for i=1,15 do
		self[string.format('m_outerFrame%d',i)]:setVisible( false )
	end

	local other_uis = {
		self.m_spriteMoreItemsBot
	}

	for _,v in ipairs(other_uis) do
		v:setVisible( false )
	end

	local ds = 10
	local ds2 = 10
	for i,v in ipairs(self.m_lineVerticals or {}) do
		local v1 = utils.getExtendClass( 'adaptContentNode', true ):create(v,'libaopusher_01.png')
		local pf = i == 1 and 1 or -1
		v1:setPositionX( v1:getPositionX(  ) + pf * ds2 )
		v1:setLocalZOrder(-1)
		local s = utils.getExtendClass( 'adaptContentNode', true ):create(v,'libaopusher_03.png')
		s:setScaleX(0.1)

		s:setPositionX( s:getPositionX(  ) + pf * ds )
	end

	local bottom1 = utils.getExtendClass( 'adaptContentNode', true ):create(self.m_outerFrame20,'libaopusher_01.png')
	local bottom2 = utils.getExtendClass( 'adaptContentNode', true ):create(self.m_outerFrame20,'libaopusher_03.png',-20,2 - self.m_outerFrame20:getContentSize(  ).height)

	if off_y > 0 then
		local bts = {bottom1,bottom2}
		for _,v in ipairs(bts) do
			v:setPositionY( v:getPositionY() - off_y + self.m_outerFrame20:getContentSize(  ).height/2 + 10 )
		end
	end
end

function LibaoPusherView:setCloseBtn(  )
	self.closeBtn2:setVisible( true )
	self.closeBtn2:addHandleOfControlEvent(function ( pSender )
    	self:closeSelf()
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
end

function LibaoPusherView:createHeaderAnima(  )
	if utils.isSpineResReady( 'LibaoPusherUIAnima_face_title' ) then
		local animaObj = utils.createSpine( 'LibaoPusherUIAnima_face_title', 'title' )
		self.m_headAnima:addChild(animaObj)
		animaObj:setPosition(-300,-40)
	end
end

function LibaoPusherView:createLineLight( off_y )
	off_y = off_y or 0
	if utils.isSpineResReady( 'LibaoPusherUIAnima_face_light' ) then
		local line_width = 30
	    local line_heigth = self.m_infoList2:getContentSize(  ).height + off_y
	    local look_nodes = {self.m_frame1,self.m_frame2}

	    self.m_lineVerticals = {}
	    for i=1,2 do
		    local clipNode = CCClipNode:call("create", line_width, line_heigth )
		    table.insert(self.m_lineVerticals,clipNode)
		    clipNode = tolua.cast(clipNode, "cc.Node")
		    clipNode:setAnchorPoint( cc.p(0.5,0) )
		    local look_node = look_nodes[i]
		    local pa = look_nodes[i]:getParent(  )

		    clipNode:setPosition( cc.p( look_node:getPosition(  ) ) )
		    clipNode:setPositionY( clipNode:getPositionY() - (off_y > 0 and (off_y - 20) or 0) )
		    pa:addChild(clipNode,10)

		    local animaObj = utils.createSpine( 'LibaoPusherUIAnima_face_light', 'line_light' )
			clipNode:addChild(animaObj)
			animaObj:setPositionX( line_width / 2 )
			animaObj:setPositionY( animaObj:getPositionY() + off_y/2 )
	    end
	end
end

function LibaoPusherView:createParticle(  )
	if not utils.isSpineResReady( 'LibaoPusherUIAnima_face_light' ) then
		return
	end
	
	local tblParticle = {
		{'LibaoPusherUI_caihua.plist',{0,0}},
		{'LibaoPusherUI_hongbao.plist',{0,0}},
	}
	local pars = {}
	local fileUtils = cc.FileUtils:getInstance()
    for i,v in ipairs(tblParticle) do
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local plistPath = rootPath .. "skinparticle/" .. v[1]
        if fileUtils:isFileExist(plistPath) then
	        local particle = ParticleController:call("createParticleForLua", plistPath)
	        if particle then
	            particle:setPosition(unpack(v[2]))
	            particle:setContentSize(999999,9999999)
	            particle:setVisible(true)
	            self.m_parRoot:addChild(particle)
	            table.insert(pars,particle)
	        end
        end
    end
end

function LibaoPusherView:getLibaoPart( libaoIds )
	local tl = Drequire("game.LiBao.LibaoPusher.LibaoPusherLibaoPart"):create(libaoIds)
	return tl
end

function LibaoPusherView:onTouchBegan(x, y)
	if x < 1 and y < 1 then
		return
	end
	if not isTouchInside(self.m_infoList2,x ,y) then
		return true
	end
	return false
end

function LibaoPusherView:onTouchMoved(x, y)
end

function LibaoPusherView:onTouchEnded(x, y)
end

function LibaoPusherView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function LibaoPusherView:tryCloseSelf(  )
	local next_cd = self:getMgrIns():getGroupShortestEndTime(self.m_group_name)
	if not next_cd then
		PopupViewController:call("removePopupView", self)
	end
end

function LibaoPusherView:getMgrIns(  )
	local mgrIns = self.m_mgrIns
	if not mgrIns then
		mgrIns = require("game.LiBao.LibaoPusher.LibaoPusherMgr").getInstance()
		self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function LibaoPusherView:onCleanup(  )
	-- if not self.m_from or self.m_from ~= "fromIcon" then
	-- 	if self:getMgrIns():getGroupShortestEndTime(self.m_group_name) then
	-- 		self:getMgrIns():tryCreateIcon(self.m_group_name)
	-- 	end
	-- end

	self:getMgrIns():getAfterBuyEvent():remove(self.tryCloseSelf,self)
	self:getMgrIns():getCloseViewEvent():remove(self.closeSelf,self)
end

function LibaoPusherView:adjustModelLayer(  )
	local ts = self.m_ccbNode:getContentSize()
    self:call("setModelLayerPosition", cc.p(-ts.width/2 ,-ts.height/2))
end

return LibaoPusherView
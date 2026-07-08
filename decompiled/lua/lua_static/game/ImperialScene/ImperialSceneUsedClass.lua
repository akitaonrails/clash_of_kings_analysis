ParticelBatchLayer = class("ParticelBatchLayer", function (  )
	return cc.Node:create()
end)

function ParticelBatchLayer:ctor(  )
	
end

function ParticelBatchLayer:addParticle( particle )
	--MyPrint("ParticelBatchLayer:addParticle")
	if nil == particle then
		return 
	end
	local pbl = particle:getBlendFunc()
	--dump(pbl, "pbl")
	local ptext = particle:getTexture()
	local children = self:getChildren()
	local added = false
	for i=1,#children do
		if added == false then
			local child = children[i]
			local bl = child:getBlendFunc()
			local text = child:getTexture()
			--dump("bl", bl)
			if bl.src == pbl.src and bl.dst == pbl.dst and ptext:getName() == text:getName() then
				--MyPrint("child:addChild(particle)")
				child:addChild(particle)
				added = true
			end
		end
	end
	if added == false then
		--MyPrint("cc.ParticleBatchNode:createWithTexture")
		--MyPrint(ptext)
		local batch = cc.ParticleBatchNode:createWithTexture(ptext)
		batch:setBlendFunc(pbl)
		batch:addChild(particle)
		self:addChild(batch)
	end
end

function ParticelBatchLayer:removeParticleByName( pname )
	
end

function ParticelBatchLayer:removeParticleByTag( tag )
	
end
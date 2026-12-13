.PHONY: test demo grafico serve clean

test:
	chmod +x bin/ara362
	./bin/ara362 test

demo:
	./bin/ara362 demo

grafico:
	./bin/ara362 grafico > assets/grafico.svg

serve:
	./bin/ara362 serve

clean:
	rm -rf src/.precomp tests/.precomp


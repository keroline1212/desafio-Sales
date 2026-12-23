
import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import buscarAtendimentos from '@salesforce/apex/CaseController.buscarAtendimentos';

export default class CentralAtendimentos extends NavigationMixin(LightningElement) {

    atendimentos = [];
    erro;

    termoPesquisa = '';
    statusSelecionado = '';
    atendimentoSelecionado;

    colunas = [
        { label: 'Número', fieldName: 'recordUrl', type: 'url', typeAttributes: { label: { fieldName: 'CaseNumber' } } },
        { label: 'Assunto', fieldName: 'Subject' },
        { label: 'Status', fieldName: 'Status' },
        { label: 'Prioridade', fieldName: 'Priority' },
        { label: 'Origem', fieldName: 'Origin' }
    ];

    opcoesStatus = [
        { label: 'Todos os status', value: '' },
        { label: 'Novo', value: 'New' },
        { label: 'Em andamento', value: 'Working' },
        { label: 'Concluído', value: 'Closed' }
    ];

    @wire(buscarAtendimentos)
    carregarAtendimentos({ data, error }) {
        if (data) {
            this.atendimentos = data;
            this.erro = undefined;
            this.atendimentos = data.map((caso) => {
                return {
                    ...caso,

                    CaseNumber: caso.CaseNumber,

                    recordUrl: `/lightning/r/Case/${caso.Id}/view`
                };
            });
        } else if (error) {
            this.atendimentos = [];
            this.erro = error;
            console.error('Erro ao carregar atendimentos:', error);
        }
    }

    handlePesquisa(event) {
        this.termoPesquisa = event.target.value;
    }

    handleStatus(event) {
        this.statusSelecionado = event.detail.value;
    }

    get atendimentosFiltrados() {
        const pesquisa = (this.termoPesquisa || '').toLowerCase();

        return this.atendimentos.filter((item) => {
            const assunto = (item.Subject || '').toLowerCase();

            const assuntoCorresponde = assunto.includes(pesquisa);

            const statusCorresponde =
                !this.statusSelecionado ||
                item.Status === this.statusSelecionado;

            return assuntoCorresponde && statusCorresponde;
        });
    }

    handleSelecao(event) {
        const selecionados = event.detail.selectedRows;

        this.atendimentoSelecionado =
            selecionados.length > 0 ? selecionados[0] : undefined;
    }
}
